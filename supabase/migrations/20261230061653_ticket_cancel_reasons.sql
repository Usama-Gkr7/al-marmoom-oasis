-- Rides, tours and henna get their own cancel reasons: "Dish ran out" made no sense for a camel ride.
-- The lists live in private.cancel_reasons and, for the table check, in the constraint below.
-- Food keeps its four reasons; a ticket takes one of the ticket reasons (no ticket had been
-- cancelled when this was written, so every existing row passes the new check).

create function private.cancel_reasons(p_type public.order_type)
returns text[]
language sql
immutable
set search_path = ''
as $$
  select case p_type
    when 'food' then array['Dish ran out', 'Guest changed their mind', 'Kitchen problem', 'Wrong order taken']
    else array['Not running right now', 'Weather or safety', 'Henna artist not available', 'Guest did not come',
      'Guest changed their mind', 'Wrong ticket taken']
  end;
$$;
revoke execute on function private.cancel_reasons(public.order_type) from public, anon, authenticated;

alter table public.orders drop constraint orders_cancel_reason_check;
alter table public.orders add constraint orders_cancel_reason_check
  check (cancel_reason is null
    or (type = 'food' and cancel_reason in ('Dish ran out', 'Guest changed their mind', 'Kitchen problem',
      'Wrong order taken'))
    or (type = 'activity' and cancel_reason in ('Not running right now', 'Weather or safety',
      'Henna artist not available', 'Guest did not come', 'Guest changed their mind', 'Wrong ticket taken')));

create or replace function private.cancel_order(p_order uuid, p_reason text, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := (select auth.uid());
  v_role text := coalesce(private.current_user_type()::text, 'guest');
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_order public.orders;
  v_pay public.wallet_entries;
  v_bonus bigint := 0;
  v_paid bigint := 0;
  v_shift public.shifts;
  v_share_before bigint;
  v_aed text;
  v_cash_by_admin boolean := false;
begin
  if v_role not in ('staff', 'kitchen', 'admin') then
    perform private.app_error('FORBIDDEN', 'Only staff can cancel an order.');
  end if;
  if p_reason is null or char_length(v_note) > 120 then
    perform private.app_error('VALIDATION_FAILED', 'Pick a reason (and keep the note under 120 characters).');
  end if;
  select * into v_order from public.orders where id = p_order for update;
  if not found then
    perform private.app_error('NOT_FOUND', 'This order does not exist.', jsonb_build_object('order_id', p_order));
  end if;
  -- Food and tickets each have their own reasons (the same lists as the app's cancel sheet).
  if p_reason not in (select unnest(private.cancel_reasons(v_order.type))) then
    perform private.app_error('VALIDATION_FAILED', 'Pick a reason (and keep the note under 120 characters).');
  end if;
  -- A second tap on the same order returns it as it is: nothing is refunded twice.
  if v_order.status::text = 'cancelled' then
    return private.order_json(v_order);
  end if;
  if v_order.status not in ('paid', 'cooking') then
    perform private.app_error('INVALID_STATUS', 'Only an order that is not ready yet can be cancelled.',
      jsonb_build_object('status', v_order.status));
  end if;
  if v_role = 'staff' and v_order.status = 'cooking' then
    perform private.app_error('INVALID_STATUS', 'The kitchen has started cooking. Ask the kitchen to cancel it.',
      jsonb_build_object('status', v_order.status));
  end if;
  -- A cash order is handed back from the drawer it went into, so its shift must still be open; the
  -- shift lock makes ending the shift wait, so the count never misses or double-counts it.
  if v_order.payment = 'cash' then
    select * into v_shift from public.shifts where id = v_order.shift_id;
    perform pg_advisory_xact_lock(hashtextextended('shift:' || v_shift.staff_id::text, 0));
    -- After the shift closed the drawer is counted and gone: only an admin cancels, and the cash is
    -- handed back by that admin, outside any drawer (the shift keeps the order in its totals).
    if (select status from public.shifts where id = v_order.shift_id) <> 'open' then
      if v_role <> 'admin' then
        perform private.app_error('SHIFT_CLOSED', 'This shift is closed. Ask an admin to cancel this cash order.');
      end if;
      v_cash_by_admin := true;
    end if;
  end if;

  if v_order.payment = 'wallet' then
    perform private.lock_wallet(v_order.user_id);
    select * into v_pay from public.wallet_entries where id = v_order.wallet_entry_id and kind = 'order_payment';
    if not found then
      perform private.app_error('NOT_FOUND', 'The payment for this order was not found. Ask an admin.');
    end if;
    -- One payment can cover a food order and tickets. Each order's bonus share is the step in a
    -- running total (orders by id), so the shares of all orders add up to exactly the bonus spent.
    select coalesce(sum(o.total_fils), 0) into v_share_before from public.orders o
    where o.wallet_entry_id = v_order.wallet_entry_id and o.id < v_order.id;
    v_bonus := floor((-v_pay.bonus_fils)::numeric * (v_share_before + v_order.total_fils)
                 / -(v_pay.paid_fils + v_pay.bonus_fils))
             - floor((-v_pay.bonus_fils)::numeric * v_share_before / -(v_pay.paid_fils + v_pay.bonus_fils));
    v_paid := v_order.total_fils - v_bonus;
    -- Keys with a random part, so no key a client chose can ever block or fake a cancel refund.
    if v_paid > 0 then
      insert into public.wallet_entries (user_id, kind, paid_fils, reference, idempotency_key, created_by)
      values (v_order.user_id, 'order_refund', v_paid, 'Order ' || v_order.number || ' cancelled',
        'cancel:' || gen_random_uuid(), v_actor);
    end if;
    if v_bonus > 0 then
      insert into public.wallet_entries (user_id, kind, bonus_fils, bonus_expires_at, reference, idempotency_key,
        created_by)
      values (v_order.user_id, 'bonus_credit', v_bonus,
        now() + make_interval(days => private.setting_number('bonus_credit_expiry_days', 30)::integer),
        'Order ' || v_order.number || ' cancelled', 'cancel:' || gen_random_uuid(), v_actor);
    end if;
    if v_order.points > 0 then
      insert into public.points_entries (user_id, kind, points, reference, idempotency_key, created_by)
      values (v_order.user_id, 'adjustment', -v_order.points, 'Order ' || v_order.number || ' cancelled',
        'cancel:' || gen_random_uuid(), v_actor);
    end if;
  end if;

  update public.orders set status = 'cancelled', cancelled_at = clock_timestamp(), cancelled_by = v_actor,
    cancel_reason = p_reason, cancel_note = v_note
  where id = p_order returning * into v_order;

  if v_order.user_id is not null then
    v_aed := regexp_replace(to_char(v_order.total_fils / 100.0, 'FM999,999,990.00'), '\.00$', '');
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (v_order.user_id, case when v_order.type = 'activity' then 'ticket' else 'order' end,
      case when v_order.type = 'activity' then 'Ticket ' else 'Order ' end || v_order.number || ' cancelled',
      'AED ' || v_aed || ' is back in your wallet. Reason: ' || lower(p_reason) || '.',
      jsonb_build_object('order_id', v_order.id, 'number', v_order.number, 'status', 'cancelled'), true);
  end if;
  insert into public.audit_log (actor, action, target_user, details)
  values (v_actor, 'order.cancel', v_order.user_id, jsonb_build_object('order_id', v_order.id,
    'number', v_order.number, 'reason', p_reason, 'note', v_note, 'total_fils', v_order.total_fils,
    'payment', v_order.payment, 'refund_paid_fils', v_paid, 'refund_bonus_fils', v_bonus,
    'cash_handed_back_by_admin', v_cash_by_admin));
  return private.order_json(v_order);
end;
$function$;
