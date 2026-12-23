-- Shorter My QR codes that scan reliably: 32 hex characters (122 random bits, enough for a code that
-- lives 2 minutes and pays once). The app shows them in capitals so the QR uses the denser
-- alphanumeric mode; the server reads either case. Older 64-character codes still work until they expire.

create or replace function private.my_qr_code()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := (select auth.uid());
  v_token text := replace(gen_random_uuid()::text, '-', '');
  v_expires timestamptz := now() + interval '2 minutes';
begin
  if v_user is null or not exists (select 1 from public.profiles where id = v_user) then
    perform private.app_error('FORBIDDEN', 'Please sign in again.');
  end if;
  delete from public.qr_tokens where user_id = v_user and expires_at < now() - interval '1 day';
  insert into public.qr_tokens (token_hash, user_id, expires_at)
  values (encode(sha256(convert_to(v_token, 'UTF8')), 'hex'), v_user, v_expires);
  return jsonb_build_object('code', 'AMO:' || upper(v_token), 'expires_at', v_expires);
end;
$$;

create or replace function private.qr_guest(p_code text, p_staff uuid, p_key text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_token text := substring(lower(btrim(coalesce(p_code, ''))) from '^amo:([0-9a-f]{32}|[0-9a-f]{64})$');
  v_row public.qr_tokens;
begin
  if v_token is null then
    perform private.app_error('VALIDATION_FAILED', 'This is not an Al Marmoom QR code.');
  end if;
  select * into v_row from public.qr_tokens
  where token_hash = encode(sha256(convert_to(v_token, 'UTF8')), 'hex') for update;
  if not found
     or (v_row.used_at is null and v_row.expires_at < now())
     or (v_row.used_at is not null and (v_row.used_by is distinct from p_staff or v_row.used_key is distinct from p_key)) then
    perform private.app_error('QR_EXPIRED', 'This code has expired. Ask the guest to open My QR again.');
  end if;
  if p_key is not null and v_row.used_at is null then
    update public.qr_tokens set used_by = p_staff, used_key = p_key, used_at = now()
    where token_hash = v_row.token_hash;
  end if;
  return v_row.user_id;
end;
$$;

revoke execute on function private.qr_guest(text, uuid, text) from public, anon, authenticated;
