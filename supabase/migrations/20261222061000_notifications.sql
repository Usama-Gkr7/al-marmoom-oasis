-- Notifications: written by the server when an order moves on or money is added, read by the guest
-- in the app (Realtime) and, when marked push, sent to their devices by the Edge Function send-push.
-- Live setup after this migration (see supabase/README.md): deploy send-push, set its secret
-- FIREBASE_SERVICE_ACCOUNT, and store its URL in Vault as push_function_url.

-- pg_net lets the database call send-push. Hosted Supabase has it; plain Postgres (tests) does not.
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_net') then
    create extension if not exists pg_net;
  end if;
end $$;

-- The guest's switches (Profile > Notifications). Offers are stored now and used when offers start.
alter table public.profiles
  add column notify_orders boolean not null default true,
  add column notify_rides boolean not null default true,
  add column notify_offers boolean not null default true;
grant update (notify_orders, notify_rides, notify_offers) on public.profiles to authenticated;

create table public.notifications (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  kind text not null check (kind in ('order', 'ticket', 'wallet', 'offer')),
  title text not null check (char_length(title) between 1 and 120),
  body text not null default '' check (char_length(body) <= 300),
  data jsonb not null default '{}'::jsonb,
  -- Whether to send it to the guest's devices, and when send-push claimed it (sent once).
  push boolean not null default false,
  pushed_at timestamptz,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index notifications_user_created_idx on public.notifications (user_id, created_at desc);
create index notifications_unread_idx on public.notifications (user_id) where read_at is null;

alter table public.notifications enable row level security;
create policy "Users read their own notifications" on public.notifications for select
  to authenticated using (user_id = (select auth.uid()));
create policy "Users mark their own notifications read" on public.notifications for update
  to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
revoke all on public.notifications from anon, authenticated;
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;
grant all on public.notifications to service_role;

-- Devices that receive push. A token belongs to one guest at a time (the last one signed in on it).
create table public.push_tokens (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  token text not null unique check (char_length(token) between 20 and 4096),
  platform text not null check (platform in ('web', 'android', 'ios')),
  created_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now()
);

create index push_tokens_user_idx on public.push_tokens (user_id);

alter table public.push_tokens enable row level security;
create policy "Users see their own devices" on public.push_tokens for select
  to authenticated using (user_id = (select auth.uid()));
create policy "Users remove their own devices" on public.push_tokens for delete
  to authenticated using (user_id = (select auth.uid()));
revoke all on public.push_tokens from anon, authenticated;
grant select, delete on public.push_tokens to authenticated;
grant all on public.push_tokens to service_role;

create function private.register_push_token(p_user uuid, p_token text, p_platform text)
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
  insert into public.push_tokens (user_id, token, platform)
  values (p_user, p_token, p_platform)
  on conflict (token) do update
    set user_id = excluded.user_id, platform = excluded.platform, last_seen_at = now();
  -- Keep the 10 most recent devices per guest, so one account cannot fan pushes out endlessly.
  delete from public.push_tokens
  where user_id = p_user and id not in (
    select id from public.push_tokens where user_id = p_user order by last_seen_at desc, id desc limit 10);
end;
$$;

revoke execute on function private.register_push_token(uuid, text, text) from public, anon;
grant execute on function private.register_push_token(uuid, text, text) to authenticated;

create function public.register_push_token(p_token text, p_platform text)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.register_push_token((select auth.uid()), p_token, p_platform);
$$;

revoke execute on function public.register_push_token(text, text) from public, anon;
grant execute on function public.register_push_token(text, text) to authenticated;

-- Asks the Edge Function send-push to deliver one notification. Its URL is kept in Vault as
-- push_function_url; where pg_net or that URL is missing (local tests) nothing is sent.
create function private.dispatch_push(p_id bigint)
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
    using v_url, jsonb_build_object('id', p_id);
exception when others then
  -- A push is a courtesy: a failure is logged and never undoes the order or payment that caused it.
  raise warning 'push dispatch for notification % failed: %', p_id, sqlerrm;
end;
$$;

revoke execute on function private.dispatch_push(bigint) from public, anon, authenticated;

create function private.on_notification_created()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.dispatch_push(new.id);
  return null;
end;
$$;

create trigger notifications_dispatch_push after insert on public.notifications
  for each row when (new.push) execute function private.on_notification_created();

-- Order status: forward only, by staff, kitchen or admin (the kitchen board and counter use it later).
create function private.set_order_status(p_order uuid, p_status public.order_status)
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
  if p_status is null or p_status <= v_order.status or (v_order.type = 'activity' and p_status = 'cooking') then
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

revoke execute on function private.set_order_status(uuid, public.order_status) from public, anon;
grant execute on function private.set_order_status(uuid, public.order_status) to authenticated;

create function public.set_order_status(p_order uuid, p_status public.order_status)
returns jsonb
language sql
security invoker
set search_path = ''
as $$
  select private.set_order_status(p_order, p_status);
$$;

revoke execute on function public.set_order_status(uuid, public.order_status) from public, anon;
grant execute on function public.set_order_status(uuid, public.order_status) to authenticated;

-- Notification when an order moves on. Food: preparing (in-app) and ready (push). Tickets: ready (push).
create function private.on_order_status_changed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile public.profiles;
  v_data jsonb := jsonb_build_object('order_id', new.id, 'number', new.number, 'status', new.status);
begin
  select * into v_profile from public.profiles where id = new.user_id;
  if new.type = 'food' and new.status = 'cooking' then
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (new.user_id, 'order', 'We''re preparing ' || new.number, 'We''ll tell you when it''s ready.', v_data, false);
  elsif new.type = 'food' and new.status = 'ready' then
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (new.user_id, 'order', 'Your order ' || new.number || ' is ready', 'Collect it at the counter.', v_data,
      v_profile.notify_orders);
  elsif new.type = 'activity' and new.status = 'ready' then
    insert into public.notifications (user_id, kind, title, body, data, push)
    values (new.user_id, 'ticket', 'Ticket ' || new.number || ' is ready',
      'Please go to ' || coalesce(new.station, 'the activity desk') || '.', v_data, v_profile.notify_rides);
  end if;
  return null;
end;
$$;

create trigger orders_notify_status after update of status on public.orders
  for each row when (old.status is distinct from new.status) execute function private.on_order_status_changed();

-- Notification when money is added (top-ups, bonus) or refunded to the guest's card (taken out of the
-- wallet). Pushed when someone else did it: cash at the counter, an admin refund.
create function private.on_wallet_credit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_amount bigint := abs(new.paid_fils + new.bonus_fils);
  v_aed text;
begin
  if new.kind not in ('card_top_up', 'cash_top_up', 'test_top_up', 'bonus_credit', 'refund') then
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

create trigger wallet_entries_notify_credit after insert on public.wallet_entries
  for each row execute function private.on_wallet_credit();

-- Live updates in the app (Realtime respects the read policies above).
do $$
begin
  declare
    v_table text;
  begin
    if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
      return;
    end if;
    foreach v_table in array array['orders', 'notifications', 'wallet_entries'] loop
      if not exists (select 1 from pg_publication_tables
                     where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = v_table) then
        execute format('alter publication supabase_realtime add table public.%I', v_table);
      end if;
    end loop;
  end;
end $$;
