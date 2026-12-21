-- Test top-ups: while Stripe is not connected, a signed-in guest can add money to their own wallet
-- without a card, so ordering can be tested end to end. The test_top_ups_enabled switch ships off (0);
-- the test project turns it on by hand, and local seed data turns it on. Lines have their own kind,
-- test_top_up, so reports can tell them from card money.
-- shortcut: test money counts as own money (it earns points and an admin could refund it); before
-- launch, switch it off and start the live wallets clean.

insert into public.settings (key, value, description, sample) values
  ('top_up_min_fils', '5000', 'Smallest card or test top-up a guest can make (fils)', true),
  ('top_up_max_fils', '500000', 'Largest card or test top-up in one payment (fils)', true),
  ('test_top_ups_enabled', '0', 'Allow adding money without a card for testing (1 on, 0 off)', false)
on conflict (key) do nothing;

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
     or (new.key like '%\_enabled' and v not in (0, 1))
     or ((new.key like '%\_minutes' or new.key like '%\_days') and (v > 100000 or v <> trunc(v))) then
    raise exception 'Setting % is out of range', new.key using errcode = '23514';
  end if;
  new.updated_by := (select auth.uid());
  return new;
end;
$$;

-- Test top-ups are own money, like card and cash top-ups.
alter table public.wallet_entries drop constraint if exists wallet_entries_check1;
alter table public.wallet_entries drop constraint if exists wallet_entries_check2;
alter table public.wallet_entries add constraint wallet_entries_sign_by_kind check (
  case when kind in ('card_top_up', 'cash_top_up', 'test_top_up', 'bonus_credit')
    then paid_fils >= 0 and bonus_fils >= 0
    else paid_fils <= 0 and bonus_fils <= 0
  end
);
alter table public.wallet_entries add constraint wallet_entries_top_up_no_bonus
  check (kind not in ('card_top_up', 'cash_top_up', 'test_top_up') or bonus_fils = 0);

create or replace function private.credit_wallet(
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
     or p_kind not in ('card_top_up', 'cash_top_up', 'test_top_up', 'bonus_credit')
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

create function private.test_top_up(p_user uuid, p_amount_fils bigint, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Only for the signed-in guest, even if this function is reached directly.
  if p_user is null or p_user is distinct from (select auth.uid()) then
    perform private.app_error('FORBIDDEN', 'Please sign in again.');
  end if;
  if private.setting_number('test_top_ups_enabled', 0) <> 1 then
    perform private.app_error('TEST_TOP_UPS_OFF', 'Adding money without a card is switched off.');
  end if;
  if p_amount_fils is null or p_amount_fils % 100 <> 0
     or p_amount_fils < private.setting_number('top_up_min_fils', 5000)
     or p_amount_fils > private.setting_number('top_up_max_fils', 500000) then
    perform private.app_error('VALIDATION_FAILED',
      'Choose a whole amount from AED ' || (private.setting_number('top_up_min_fils', 5000) / 100)::bigint
        || ' to AED ' || (private.setting_number('top_up_max_fils', 500000) / 100)::bigint || '.',
      jsonb_build_object('amount_fils', p_amount_fils));
  end if;
  return private.credit_wallet(p_user, 'test_top_up', p_amount_fils, 0, 'Test top-up (no card)',
    p_idempotency_key, p_user);
end;
$$;

revoke execute on function private.test_top_up(uuid, bigint, text) from public, anon;
grant execute on function private.test_top_up(uuid, bigint, text) to authenticated;

-- The signed-in guest tops up their own wallet only: the user comes from the session, never the request.
create function public.test_top_up(p_amount_fils bigint, p_idempotency_key text)
returns jsonb
language sql
security invoker
set search_path = ''
as $$
  select private.test_top_up((select auth.uid()), p_amount_fils, p_idempotency_key);
$$;

revoke execute on function public.test_top_up(bigint, text) from public, anon;
grant execute on function public.test_top_up(bigint, text) to authenticated;
