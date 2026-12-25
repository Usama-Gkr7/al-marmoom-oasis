-- My QR codes are limited to ten a minute for each guest. The app asks for one about every two
-- minutes while the screen is open, so more than ten a minute can only be a script.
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
  -- A code lives two minutes, so one that ends more than a minute from now was made in the last minute.
  if (select count(*) from public.qr_tokens where user_id = v_user and expires_at > now() + interval '1 minute') >= 10 then
    perform private.app_error('RATE_LIMITED', 'Too many codes. Wait a minute and open My QR again.');
  end if;
  delete from public.qr_tokens where user_id = v_user and expires_at < now() - interval '1 day';
  insert into public.qr_tokens (token_hash, user_id, expires_at)
  values (encode(sha256(convert_to(v_token, 'UTF8')), 'hex'), v_user, v_expires);
  return jsonb_build_object('code', 'AMO:' || upper(v_token), 'expires_at', v_expires);
end;
$$;
