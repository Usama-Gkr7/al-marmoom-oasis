-- Admin refund of a guest's own (paid) money. Bonus credit is never refunded.
-- The checks run in private.refund_wallet (security definer, not exposed); public.refund_wallet is
-- the thin API entry point and runs with the caller's own rights.

create function private.refund_wallet(
  p_user uuid,
  p_amount_fils bigint,
  p_reason text,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_reason text := btrim(p_reason);
  v_existing public.wallet_entries;
  v_total record;
  v_id bigint;
begin
  if not (select private.is_admin()) then
    perform private.app_error('FORBIDDEN', 'Only an admin can refund.', '{}');
  end if;
  if coalesce(p_amount_fils, 0) <= 0 or p_amount_fils > private.setting_number('wallet_max_balance_fils', 500000)
     or v_reason is null or char_length(v_reason) not between 1 and 200
     or coalesce(char_length(p_idempotency_key), 0) not between 8 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'A refund needs an amount and a reason (up to 200 characters).',
      jsonb_build_object('amount_fils', p_amount_fils));
  end if;
  if not exists (select 1 from public.profiles where id = p_user) then
    perform private.app_error('NOT_FOUND', 'This guest does not exist.', jsonb_build_object('user_id', p_user));
  end if;

  perform private.lock_wallet(p_user);
  select * into v_existing from public.wallet_entries
    where user_id = p_user and idempotency_key = p_idempotency_key;
  if found then
    if v_existing.kind <> 'refund' or -v_existing.paid_fils <> p_amount_fils then
      perform private.app_error('IDEMPOTENCY_CONFLICT', 'This request was already used for a different amount.',
        jsonb_build_object('idempotency_key', p_idempotency_key));
    end if;
    select * into v_total from private.wallet_total(p_user);
    return jsonb_build_object('entry_id', v_existing.id, 'paid_fils', v_existing.paid_fils,
      'balance_fils', v_total.paid + v_total.bonus);
  end if;

  select * into v_total from private.wallet_total(p_user);
  if v_total.paid < p_amount_fils then
    perform private.app_error('INSUFFICIENT_BALANCE', 'The guest has less of their own money than this refund.',
      jsonb_build_object('paid_fils', v_total.paid, 'amount_fils', p_amount_fils));
  end if;

  insert into public.wallet_entries (user_id, kind, paid_fils, reference, idempotency_key, created_by)
  values (p_user, 'refund', -p_amount_fils, v_reason, p_idempotency_key, v_actor)
  returning id into v_id;

  insert into public.audit_log (actor, action, target_user, details)
  values (v_actor, 'wallet.refund', p_user, jsonb_build_object('entry_id', v_id,
    'paid_fils', -p_amount_fils, 'reason', v_reason));

  return jsonb_build_object('entry_id', v_id, 'paid_fils', -p_amount_fils,
    'balance_fils', v_total.paid + v_total.bonus - p_amount_fils);
end;
$$;

revoke execute on function private.refund_wallet(uuid, bigint, text, text) from public, anon;
grant execute on function private.refund_wallet(uuid, bigint, text, text) to authenticated;

create function public.refund_wallet(
  p_user uuid,
  p_amount_fils bigint,
  p_reason text,
  p_idempotency_key text
)
returns jsonb
language sql
security invoker
set search_path = ''
as $$
  select private.refund_wallet(p_user, p_amount_fils, p_reason, p_idempotency_key);
$$;

revoke execute on function public.refund_wallet(uuid, bigint, text, text) from public, anon;
-- Admins only: the admin check is inside. The service role has no signed-in user, so it is not granted.
grant execute on function public.refund_wallet(uuid, bigint, text, text) to authenticated;
