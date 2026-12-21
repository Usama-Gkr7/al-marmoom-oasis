-- Balances and the only functions that add or take money and points.
--
-- Errors use one shape: the message is a code from docs/api.md, the hint is a plain sentence and
-- the detail is JSON with the numbers. The SQLSTATE is PT<http status> (PT400, PT403, PT404,
-- PT409), which the Data API turns into that HTTP status; Edge Functions pass the same code on as
-- { "error": { code, message, details } }.
--
-- Bonus credit expires 30 days after it is given and is spent first. The spendable bonus is
-- therefore least(bonus balance, unexpired bonus credits): spending always used the oldest credit
-- first, so whatever was not spent of the expired credits is gone. A later job only records that
-- as a bonus_expiry line; until then nothing expired can be spent.
--
-- These functions rely on READ COMMITTED (Supabase's default): after taking the wallet lock each
-- statement sees money committed by the previous holder of the lock.

insert into public.settings (key, value, description) values
  ('wallet_max_balance_fils', '500000', 'Most a wallet can hold (fils)');

-- Raises an app error in the shared shape.
create function private.app_error(p_code text, p_hint text, p_details jsonb default '{}')
returns void
language plpgsql
set search_path = ''
as $$
begin
  raise exception using
    errcode = case p_code
      when 'VALIDATION_FAILED' then 'PT400'
      when 'FORBIDDEN' then 'PT403'
      when 'NOT_FOUND' then 'PT404'
      else 'PT409' end,
    message = p_code, hint = p_hint, detail = p_details::text;
end;
$$;

-- Serialises every money change for one guest within the transaction.
create function private.lock_wallet(p_user uuid)
returns void
language sql
set search_path = ''
as $$
  select pg_advisory_xact_lock(hashtextextended('wallet:' || p_user::text, 0));
$$;

-- A numeric setting, or the fallback when missing.
create function private.setting_number(p_key text, p_fallback numeric)
returns numeric
language sql
stable
set search_path = ''
as $$
  select coalesce((select (value #>> '{}')::numeric from public.settings where key = p_key), p_fallback);
$$;

-- A guest's own money and spendable (unexpired) bonus.
create function private.wallet_total(p_user uuid, out paid bigint, out bonus bigint)
language sql
stable
set search_path = ''
as $$
  select
    coalesce((select sum(paid_fils) from public.wallet_entries where user_id = p_user), 0)::bigint,
    greatest(0, least(
      coalesce((select sum(bonus_fils) from public.wallet_entries where user_id = p_user), 0),
      coalesce((select sum(bonus_fils) from public.wallet_entries
                where user_id = p_user and kind = 'bonus_credit' and bonus_expires_at > now()), 0)
    ))::bigint;
$$;

-- Per user: own money, spendable bonus, total and points. security_invoker: callers see only the
-- rows their own access rules allow; each row reads only that guest's lines.
create view public.wallet_balances with (security_invoker = true) as
select
  p.id as user_id,
  w.paid_fils,
  w.bonus_fils,
  (w.paid_fils + w.bonus_fils)::bigint as balance_fils,
  pt.points
from public.profiles p
cross join lateral (
  select
    coalesce(sum(e.paid_fils), 0)::bigint as paid_fils,
    greatest(0, least(
      coalesce(sum(e.bonus_fils), 0),
      coalesce(sum(e.bonus_fils) filter (where e.kind = 'bonus_credit' and e.bonus_expires_at > now()), 0)
    ))::bigint as bonus_fils
  from public.wallet_entries e where e.user_id = p.id
) w
cross join lateral (
  select coalesce(sum(x.points), 0)::bigint as points from public.points_entries x where x.user_id = p.id
) pt;

revoke all on public.wallet_balances from anon, authenticated;
grant select on public.wallet_balances to authenticated, service_role;

-- Adds money: a card or cash top-up (own money) or bonus credit.
create function private.credit_wallet(
  p_user uuid,
  p_kind public.wallet_entry_kind,
  p_paid_fils bigint,
  p_bonus_fils bigint,
  p_reference text,
  p_idempotency_key text,
  p_actor uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_existing public.wallet_entries;
  v_total record;
  v_max bigint := private.setting_number('wallet_max_balance_fils', 500000)::bigint;
  v_id bigint;
begin
  if p_kind is null or p_paid_fils is null or p_bonus_fils is null
     or p_kind not in ('card_top_up', 'cash_top_up', 'bonus_credit')
     or p_paid_fils < 0 or p_bonus_fils < 0 or p_paid_fils > v_max or p_bonus_fils > v_max
     or p_paid_fils + p_bonus_fils = 0
     or (p_kind = 'bonus_credit' and p_paid_fils <> 0)
     or (p_kind <> 'bonus_credit' and p_bonus_fils <> 0)
     or coalesce(char_length(p_idempotency_key), 0) not between 8 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'The top-up amount or type is not valid.',
      jsonb_build_object('kind', p_kind, 'paid_fils', p_paid_fils, 'bonus_fils', p_bonus_fils));
  end if;
  if not exists (select 1 from public.profiles where id = p_user) then
    perform private.app_error('NOT_FOUND', 'This guest does not exist.', jsonb_build_object('user_id', p_user));
  end if;

  perform private.lock_wallet(p_user);
  select * into v_existing from public.wallet_entries
    where user_id = p_user and idempotency_key = p_idempotency_key;
  if found then
    if v_existing.kind <> p_kind or v_existing.paid_fils <> p_paid_fils or v_existing.bonus_fils <> p_bonus_fils then
      perform private.app_error('IDEMPOTENCY_CONFLICT', 'This request was already used for a different amount.',
        jsonb_build_object('idempotency_key', p_idempotency_key));
    end if;
    select * into v_total from private.wallet_total(p_user);
    return jsonb_build_object('entry_id', v_existing.id, 'paid_fils', v_existing.paid_fils,
      'bonus_fils', v_existing.bonus_fils, 'balance_fils', v_total.paid + v_total.bonus);
  end if;

  select * into v_total from private.wallet_total(p_user);
  if v_total.paid + v_total.bonus + p_paid_fils + p_bonus_fils > v_max then
    perform private.app_error('WALLET_LIMIT_EXCEEDED', 'This would take the wallet over its limit.',
      jsonb_build_object('balance_fils', v_total.paid + v_total.bonus, 'amount_fils', p_paid_fils + p_bonus_fils,
        'max_balance_fils', v_max));
  end if;

  insert into public.wallet_entries
    (user_id, kind, paid_fils, bonus_fils, bonus_expires_at, reference, idempotency_key, created_by)
  values (p_user, p_kind, p_paid_fils, p_bonus_fils,
    case when p_kind = 'bonus_credit'
      then now() + make_interval(days => private.setting_number('bonus_credit_expiry_days', 30)::int) end,
    p_reference, p_idempotency_key, p_actor)
  returning id into v_id;

  insert into public.audit_log (actor, action, target_user, details)
  values (p_actor, 'wallet.credit', p_user, jsonb_build_object('entry_id', v_id, 'kind', p_kind,
    'paid_fils', p_paid_fils, 'bonus_fils', p_bonus_fils, 'reference', p_reference));

  return jsonb_build_object('entry_id', v_id, 'paid_fils', p_paid_fils, 'bonus_fils', p_bonus_fils,
    'balance_fils', v_total.paid + v_total.bonus + p_paid_fils + p_bonus_fils);
end;
$$;

-- Takes a payment: unexpired bonus first, then own money, and in the same transaction awards
-- points for the own money taken (points_per_aed for every whole AED). All or nothing.
create function private.debit_wallet(
  p_user uuid,
  p_amount_fils bigint,
  p_reference text,
  p_idempotency_key text,
  p_actor uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_existing public.wallet_entries;
  v_total record;
  v_bonus bigint;
  v_paid bigint;
  v_points integer;
  v_id bigint;
begin
  if p_amount_fils is null or p_amount_fils <= 0
     or p_amount_fils > private.setting_number('wallet_max_balance_fils', 500000)
     or coalesce(char_length(p_idempotency_key), 0) not between 8 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'The payment amount is not valid.',
      jsonb_build_object('amount_fils', p_amount_fils));
  end if;
  if not exists (select 1 from public.profiles where id = p_user) then
    perform private.app_error('NOT_FOUND', 'This guest does not exist.', jsonb_build_object('user_id', p_user));
  end if;

  perform private.lock_wallet(p_user);
  select * into v_existing from public.wallet_entries
    where user_id = p_user and idempotency_key = p_idempotency_key;
  if found then
    if v_existing.kind <> 'order_payment' or -(v_existing.paid_fils + v_existing.bonus_fils) <> p_amount_fils then
      perform private.app_error('IDEMPOTENCY_CONFLICT', 'This request was already used for a different amount.',
        jsonb_build_object('idempotency_key', p_idempotency_key));
    end if;
    select * into v_total from private.wallet_total(p_user);
    return jsonb_build_object('entry_id', v_existing.id, 'paid_fils', v_existing.paid_fils,
      'bonus_fils', v_existing.bonus_fils, 'balance_fils', v_total.paid + v_total.bonus,
      'points', coalesce((select points from public.points_entries
        where user_id = p_user and idempotency_key = 'pts:' || p_idempotency_key), 0));
  end if;

  select * into v_total from private.wallet_total(p_user);
  if v_total.paid + v_total.bonus < p_amount_fils then
    perform private.app_error('INSUFFICIENT_BALANCE', 'Not enough balance.',
      jsonb_build_object('balance_fils', v_total.paid + v_total.bonus, 'amount_fils', p_amount_fils,
        'missing_fils', p_amount_fils - (v_total.paid + v_total.bonus)));
  end if;

  v_bonus := least(v_total.bonus, p_amount_fils);
  v_paid := p_amount_fils - v_bonus;

  insert into public.wallet_entries (user_id, kind, paid_fils, bonus_fils, reference, idempotency_key, created_by)
  values (p_user, 'order_payment', -v_paid, -v_bonus, p_reference, p_idempotency_key, p_actor)
  returning id into v_id;

  v_points := floor(floor(v_paid / 100.0) * private.setting_number('points_per_aed', 1))::integer;
  if v_points > 0 then
    insert into public.points_entries (user_id, kind, points, reference, idempotency_key, created_by)
    values (p_user, 'earned', v_points, p_reference, 'pts:' || p_idempotency_key, p_actor);
  end if;

  insert into public.audit_log (actor, action, target_user, details)
  values (p_actor, 'wallet.debit', p_user, jsonb_build_object('entry_id', v_id,
    'paid_fils', -v_paid, 'bonus_fils', -v_bonus, 'points', v_points, 'reference', p_reference));

  return jsonb_build_object('entry_id', v_id, 'paid_fils', -v_paid, 'bonus_fils', -v_bonus,
    'balance_fils', v_total.paid + v_total.bonus - p_amount_fils, 'points', v_points);
end;
$$;

-- Server-only: other database functions (owned by postgres) and the service role call these.
revoke execute on function
  private.app_error(text, text, jsonb),
  private.lock_wallet(uuid),
  private.setting_number(text, numeric),
  private.wallet_total(uuid),
  private.credit_wallet(uuid, public.wallet_entry_kind, bigint, bigint, text, text, uuid),
  private.debit_wallet(uuid, bigint, text, text, uuid)
from public, anon, authenticated;
grant execute on function
  private.credit_wallet(uuid, public.wallet_entry_kind, bigint, bigint, text, text, uuid),
  private.debit_wallet(uuid, bigint, text, text, uuid)
to service_role;

-- Keeps settings inside sensible bounds, so an admin typo cannot break the money functions.
create or replace function private.check_setting()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v numeric;
begin
  if jsonb_typeof(new.value) <> 'number' or (new.value #>> '{}')::numeric < 0 then
    raise exception 'Setting % must be a number of 0 or more', new.key using errcode = '23514';
  end if;
  v := (new.value #>> '{}')::numeric;
  if (new.key like '%\_fils' and (v > 10000000 or v <> trunc(v)))
     or (new.key = 'points_per_aed' and v > 100)
     or (new.key = 'vat_percent' and v > 100)
     or ((new.key like '%\_minutes' or new.key like '%\_days') and (v > 100000 or v <> trunc(v))) then
    raise exception 'Setting % is out of range', new.key using errcode = '23514';
  end if;
  new.updated_by := (select auth.uid());
  return new;
end;
$$;
