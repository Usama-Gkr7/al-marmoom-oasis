-- Live order tracking: a pinned notification on the guest's Android phone that updates at every
-- step of a food order (paid, cooking, ready) or ride ticket (in line, your turn), and goes away
-- when it is collected, finished or cancelled.
--
-- Every new order and every status change asks the Edge Function send-push (its URL is the same
-- Vault secret push_function_url) to send a silent update for that order. send-push calls
-- claim_live_order_push, which hands out each status of an order once, so repeated or forged calls
-- send nothing new. Only devices whose app can draw the card (live_updates) receive these.

-- The last status sent as a live update, so each step is sent once.
alter table public.orders add column live_pushed_status public.order_status;

-- Whether this device's app draws the live tracking notification (Android, from this version).
alter table public.push_tokens add column live_updates boolean not null default false;

-- register_push_token gains p_live; older apps keep calling it with two arguments.
drop function public.register_push_token(text, text);
drop function private.register_push_token(uuid, text, text);

create function private.register_push_token(p_user uuid, p_token text, p_platform text, p_live boolean default false)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_user is null or p_user is distinct from (select auth.uid()) then
    perform private.app_error('FORBIDDEN', 'Please sign in again.');
  end if;
  if coalesce(char_length(p_token), 0) not between 20 and 4096 or coalesce(p_platform, '') not in ('web', 'android', 'ios') then
    perform private.app_error('VALIDATION_FAILED', 'This device cannot receive notifications.');
  end if;
  insert into public.push_tokens (user_id, token, platform, live_updates)
  values (p_user, p_token, p_platform, coalesce(p_live, false) and p_platform = 'android')
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform, live_updates = excluded.live_updates,
        last_seen_at = now();
  -- Keep the 10 most recent devices per guest, so one account cannot fan pushes out endlessly.
  delete from public.push_tokens
  where user_id = p_user and id not in (
    select id from public.push_tokens where user_id = p_user order by last_seen_at desc, id desc limit 10);
end;
$$;

revoke execute on function private.register_push_token(uuid, text, text, boolean) from public, anon;
grant execute on function private.register_push_token(uuid, text, text, boolean) to authenticated;

create function public.register_push_token(p_token text, p_platform text, p_live boolean default false)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.register_push_token((select auth.uid()), p_token, p_platform, p_live);
$$;

revoke execute on function public.register_push_token(text, text, boolean) from public, anon;
grant execute on function public.register_push_token(text, text, boolean) to authenticated;

-- What the live notification for one order shows, handed out once per status. Null when there is
-- nothing new to send: already sent for this status, a walk-in order with no account, an old order,
-- or the guest switched that kind of alert off. Only send-push (service role) may call it; it runs
-- with the caller's rights (service role), so it needs no special privileges of its own.
create function public.claim_live_order_push(p_order uuid)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_order public.orders;
  v_wants boolean;
begin
  update public.orders o set live_pushed_status = o.status
  where o.id = p_order
    and o.user_id is not null
    and o.live_pushed_status is distinct from o.status
    and o.created_at > now() - interval '12 hours'
  returning o.* into v_order;
  if v_order.id is null then
    return null;
  end if;

  select case when v_order.type = 'food' then p.notify_orders else p.notify_rides end
  into v_wants from public.profiles p where p.id = v_order.user_id;
  if not coalesce(v_wants, false) then
    return null;
  end if;

  return jsonb_build_object(
    'order_id', v_order.id,
    'user_id', v_order.user_id,
    'number', v_order.number,
    'type', v_order.type,
    'status', v_order.status,
    'station', v_order.station,
    'ahead', v_order.queue_position,
    'placed_at_ms', (extract(epoch from v_order.created_at) * 1000)::bigint,
    'prep_minutes', coalesce((select s.value::int from public.settings s where s.key = 'food_prep_minutes'), 15),
    'activity', (select a.name from public.activities a where a.id = v_order.activity_id),
    'items', coalesce((select string_agg(case when i.quantity > 1 then i.name || ' ×' || i.quantity else i.name end, ', '
                                          order by i.id)
                       from public.order_items i where i.order_id = v_order.id), ''));
end;
$$;

revoke execute on function public.claim_live_order_push(uuid) from public, anon, authenticated;
grant execute on function public.claim_live_order_push(uuid) to service_role;
-- What the claim reads and marks, as the service role (other tables are already granted to it).
grant select, update (live_pushed_status) on public.orders to service_role;
grant select on public.order_items to service_role;

-- Asks send-push to send the live update for one order. Like dispatch_push, nothing happens where
-- pg_net or the Vault URL is missing (local tests), and a failure never undoes the order.
create function private.dispatch_live_order(p_order uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_url text;
begin
  if to_regclass('vault.decrypted_secrets') is null
     or to_regprocedure('net.http_post(text,jsonb,jsonb,jsonb,integer)') is null then
    return;
  end if;
  execute 'select decrypted_secret from vault.decrypted_secrets where name = $1' into v_url using 'push_function_url';
  if v_url is null then
    return;
  end if;
  execute 'select net.http_post(url => $1, body => $2, timeout_milliseconds => 5000)'
    using v_url, jsonb_build_object('order_id', p_order);
exception when others then
  raise warning 'live order push for % failed: %', p_order, sqlerrm;
end;
$$;

revoke execute on function private.dispatch_live_order(uuid) from public, anon, authenticated;

create function private.on_order_live()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.dispatch_live_order(new.id);
  return null;
end;
$$;

revoke execute on function private.on_order_live() from public, anon, authenticated;

create trigger orders_live_placed after insert on public.orders
  for each row when (new.user_id is not null) execute function private.on_order_live();

create trigger orders_live_status after update of status on public.orders
  for each row when (new.user_id is not null and old.status is distinct from new.status)
  execute function private.on_order_live();
