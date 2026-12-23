-- Second part of the cancel feature, in its own file: Postgres only lets a new enum value be used
-- after the statement that adds it has committed.

-- order_refund lines put money back, like top-ups; they hold own money only (bonus comes back as a
-- bonus_credit line with its own expiry).
alter table public.wallet_entries drop constraint wallet_entries_sign_by_kind;
alter table public.wallet_entries
  add constraint wallet_entries_sign_by_kind check (
    case when kind in ('card_top_up', 'cash_top_up', 'test_top_up', 'bonus_credit', 'order_refund')
      then paid_fils >= 0 and bonus_fils >= 0
      else paid_fils <= 0 and bonus_fils <= 0
    end),
  add constraint wallet_entries_order_refund_own_money check (kind <> 'order_refund' or bonus_fils = 0);

alter table public.orders
  add column cancelled_at timestamptz,
  add column cancelled_by uuid references public.profiles (id) on delete set null,
  add column cancel_reason text check (cancel_reason in
    ('Dish ran out', 'Guest changed their mind', 'Kitchen problem', 'Wrong order taken')),
  add column cancel_note text check (char_length(cancel_note) between 1 and 120),
  add constraint orders_cancel_has_reason check ((status = 'cancelled') = (cancel_reason is not null)),
  add constraint orders_cancel_has_time check ((status = 'cancelled') = (cancelled_at is not null));

create or replace function private.order_json(p_order public.orders)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_order.id, 'number', p_order.number, 'type', p_order.type, 'status', p_order.status,
    'total_fils', p_order.total_fils, 'points', p_order.points, 'station', p_order.station,
    'queue_position', p_order.queue_position, 'created_at', p_order.created_at,
    'payment', p_order.payment, 'guest_name', p_order.guest_name,
    'at_counter', p_order.placed_by is distinct from p_order.user_id,
    'cancel_reason', p_order.cancel_reason, 'cancel_note', p_order.cancel_note,
    'cancelled_at', p_order.cancelled_at,
    'order_items', coalesce((select jsonb_agg(jsonb_build_object(
        'item_id', i.item_id, 'name', i.name, 'unit_price_fils', i.unit_price_fils,
        'quantity', i.quantity, 'minutes', i.minutes, 'art', i.art, 'photo', i.photo,
        'unit_name', i.unit_name, 'note', i.note) order by i.id)
      from public.order_items i where i.order_id = p_order.id), '[]'::jsonb));
$$;

-- Status moves stay forward only; cancelling goes through cancel_order, which refunds.
create or replace function private.set_order_status(p_order uuid, p_status public.order_status)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_order public.orders;
begin
  if coalesce(private.current_user_type()::text, 'guest') = 'guest' then
    perform private.app_error('FORBIDDEN', 'Only staff can change an order.');
  end if;
  select * into v_order from public.orders where id = p_order for update;
  if not found then
    perform private.app_error('NOT_FOUND', 'This order does not exist.', jsonb_build_object('order_id', p_order));
  end if;
  if p_status is null or p_status::text = 'cancelled' or v_order.status::text = 'cancelled'
     or p_status <= v_order.status or (v_order.type = 'activity' and p_status = 'cooking') then
    perform private.app_error('INVALID_STATUS', 'An order only moves forward.',
      jsonb_build_object('from', v_order.status, 'to', p_status));
  end if;
  update public.orders set status = p_status where id = p_order returning * into v_order;
  insert into public.audit_log (actor, action, target_user, details)
  values ((select auth.uid()), 'order.status', v_order.user_id,
    jsonb_build_object('order_id', v_order.id, 'number', v_order.number, 'status', p_status));
  return private.order_json(v_order);
end;
$$;

create function private.cancel_order(p_order uuid, p_reason text, p_note text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_note text := nullif(btrim(coalesce(p_note, '')), '');
  v_order public.orders;
  v_pay public.wallet_entries;
  v_bonus bigint := 0;
  v_paid bigint := 0;
  v_shift public.shifts;
  v_share_before bigint;
  v_aed text;
begin
  if coalesce(private.current_user_type()::text, 'guest') not in ('staff', 'kitchen', 'admin') then
    perform private.app_error('FORBIDDEN', 'Only staff can cancel an order.');
  end if;
  if p_reason is null or p_reason not in ('Dish ran out', 'Guest changed their mind', 'Kitchen problem',
       'Wrong order taken') or char_length(v_note) > 120 then
    perform private.app_error('VALIDATION_FAILED', 'Pick a reason (and keep the note under 120 characters).');
  end if;
  select * into v_order from public.orders where id = p_order for update;
  if not found then
    perform private.app_error('NOT_FOUND', 'This order does not exist.', jsonb_build_object('order_id', p_order));
  end if;
  -- A second tap on the same order returns it as it is: nothing is refunded twice.
  if v_order.status::text = 'cancelled' then
    return private.order_json(v_order);
  end if;
  if v_order.status not in ('paid', 'cooking') then
    perform private.app_error('INVALID_STATUS', 'Only an order that is not ready yet can be cancelled.',
      jsonb_build_object('status', v_order.status));
  end if;
  -- A cash order is handed back from the drawer it went into, so its shift must still be open; the
  -- shift lock makes ending the shift wait, so the count never misses or double-counts it.
  if v_order.payment = 'cash' then
    select * into v_shift from public.shifts where id = v_order.shift_id;
    perform pg_advisory_xact_lock(hashtextextended('shift:' || v_shift.staff_id::text, 0));
    if (select status from public.shifts where id = v_order.shift_id) <> 'open' then
      perform private.app_error('SHIFT_CLOSED', 'This shift is closed. Ask an admin to cancel this cash order.');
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
    'payment', v_order.payment, 'refund_paid_fils', v_paid, 'refund_bonus_fils', v_bonus));
  return private.order_json(v_order);
end;
$$;

revoke execute on function private.cancel_order(uuid, text, text) from public, anon;
grant execute on function private.cancel_order(uuid, text, text) to authenticated;
create function public.cancel_order(p_order uuid, p_reason text, p_note text) returns jsonb
language sql security invoker set search_path = ''
as $$ select private.cancel_order(p_order, p_reason, p_note); $$;
revoke execute on function public.cancel_order(uuid, text, text) from public, anon;
grant execute on function public.cancel_order(uuid, text, text) to authenticated;

-- Cancelled cash orders are not in the drawer, and cancelled orders are not counted for the shift.
create or replace function private.shift_json(p_shift public.shifts)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with t as (
    select coalesce(sum(e.paid_fils), 0)::bigint as top_ups, count(*)::int as top_up_count
    from public.wallet_entries e
    where e.kind = 'cash_top_up' and e.created_by = p_shift.staff_id and e.created_at >= p_shift.started_at
      and (p_shift.ended_at is null or e.created_at <= p_shift.ended_at)
  ), c as (
    select coalesce(sum(o.total_fils) filter (where o.payment = 'cash'), 0)::bigint as cash_orders,
      (count(*) filter (where o.payment = 'cash'))::int as cash_order_count,
      coalesce(sum(o.total_fils) filter (where o.payment = 'wallet'), 0)::bigint as wallet_orders,
      count(*)::int as order_count
    from public.orders o where o.shift_id = p_shift.id and o.status::text <> 'cancelled'
  )
  select jsonb_build_object(
    'id', p_shift.id, 'station', p_shift.station, 'station_label', private.station_label(p_shift.station),
    'opening_fils', p_shift.opening_fils, 'started_at', p_shift.started_at, 'ended_at', p_shift.ended_at,
    'status', p_shift.status, 'cash_top_ups_fils', t.top_ups, 'cash_top_up_count', t.top_up_count,
    'cash_orders_fils', c.cash_orders, 'cash_order_count', c.cash_order_count,
    'wallet_orders_fils', c.wallet_orders, 'order_count', c.order_count,
    'expected_fils', coalesce(p_shift.expected_fils, p_shift.opening_fils + t.top_ups + c.cash_orders),
    'counted_fils', p_shift.counted_fils,
    'difference_fils', p_shift.counted_fils - p_shift.expected_fils)
  from t, c;
$$;

create index orders_cancelled_idx on public.orders (cancelled_at) where cancelled_at is not null;

create or replace function private.on_wallet_credit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_amount bigint := abs(new.paid_fils + new.bonus_fils);
  v_aed text;
begin
  -- A cancelled order's bonus refund is told in cancel_order's own message, so no second one here.
  if new.kind not in ('card_top_up', 'cash_top_up', 'test_top_up', 'bonus_credit', 'refund')
     or (new.kind = 'bonus_credit' and new.idempotency_key like 'cancel:%') then
    return null;
  end if;
  v_aed := regexp_replace(to_char(v_amount / 100.0, 'FM999,999,990.00'), '\.00$', '');
  insert into public.notifications (user_id, kind, title, body, data, push)
  values (new.user_id, 'wallet',
    case new.kind
      when 'bonus_credit' then 'AED ' || v_aed || ' bonus added'
      when 'refund' then 'AED ' || v_aed || ' refunded'
      else 'AED ' || v_aed || ' added to your wallet' end,
    case new.kind
      when 'cash_top_up' then 'Cash top-up at the counter.'
      when 'bonus_credit' then 'Use it before it expires.'
      when 'refund' then coalesce(new.reference, '')
      else 'Ready to spend.' end,
    jsonb_build_object('entry_id', new.id, 'kind', new.kind),
    new.kind in ('cash_top_up', 'refund'));
  return null;
end;
$$;

-- Expired bonus is recorded before any new bonus arrives. Spendable bonus is least(bonus balance,
-- unexpired credits); without this line a new credit would bring expired, unspent bonus back.
-- Callers hold the wallet lock.
create function private.record_bonus_expiry()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_gone bigint;
begin
  select greatest(0,
      coalesce(sum(bonus_fils), 0)
      - coalesce(sum(bonus_fils) filter (where kind = 'bonus_credit' and bonus_expires_at > now()), 0))
    into v_gone
  from public.wallet_entries where user_id = new.user_id;
  if v_gone > 0 then
    insert into public.wallet_entries (user_id, kind, bonus_fils, reference, idempotency_key, created_by)
    values (new.user_id, 'bonus_expiry', -v_gone, 'Unused bonus credit', 'expiry:' || gen_random_uuid(), null);
  end if;
  return new;
end;
$$;

create trigger wallet_entries_record_bonus_expiry before insert on public.wallet_entries
  for each row when (new.kind = 'bonus_credit') execute function private.record_bonus_expiry();
