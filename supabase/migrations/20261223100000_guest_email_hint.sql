-- Staff see a guest's email, partly hidden (first 3 letters and the domain), next to the masked
-- mobile, so they can tell guests with the same name apart without a full contact list.

create function private.masked_email(p_email text)
returns text
language sql
immutable
set search_path = ''
as $$
  select case when p_email is null or position('@' in p_email) < 2 then null
    else left(split_part(p_email, '@', 1), 3) || '•••@' || split_part(p_email, '@', 2) end;
$$;
revoke execute on function private.masked_email(text) from public, anon, authenticated;

create or replace function private.staff_find_guest(p_query text)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_q text := btrim(coalesce(p_query, ''));
  v_digits text;
  v_like text;
begin
  perform private.open_shift(v_staff);
  if char_length(v_q) not between 3 and 100 then
    perform private.app_error('VALIDATION_FAILED', 'Type at least 3 letters or digits.');
  end if;
  if (select count(*) from public.audit_log where target_user = v_staff and action = 'guest.search'
      and created_at > now() - interval '1 minute') >= 30 then
    perform private.app_error('RATE_LIMITED', 'Too many searches. Wait a minute and try again.');
  end if;
  insert into public.audit_log (actor, action, target_user, details)
  values (v_staff, 'guest.search', v_staff, jsonb_build_object('query', left(v_q, 100)));
  v_digits := regexp_replace(v_q, '\D', '', 'g');
  v_like := replace(replace(replace(lower(v_q), '\', '\\'), '%', '\%'), '_', '\_') || '%';
  return coalesce((select jsonb_agg(g order by g ->> 'full_name') from (
    select jsonb_build_object('id', p.id, 'full_name', p.full_name,
      'mobile', case when p.mobile is null then null
        else '••• ' || right(regexp_replace(p.mobile, '\D', '', 'g'), 4) end,
      'email', private.masked_email(p.email)) as g
    from public.profiles p
    where p.user_type = 'guest' and (
      (char_length(v_digits) >= 7 and v_digits = regexp_replace(v_q, '[\s+()-]', '', 'g')
        and regexp_replace(coalesce(p.mobile, ''), '\D', '', 'g') like '%' || v_digits || '%')
      or lower(p.full_name) like v_like
      or lower(p.full_name) like '% ' || v_like
      or lower(p.email) = lower(v_q))
    order by p.full_name
    limit 10) x), '[]'::jsonb);
end;
$$;

create or replace function private.staff_scan_guest(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_guest uuid;
begin
  perform private.open_shift(v_staff);
  v_guest := private.qr_guest(p_code, v_staff, null);
  return (select jsonb_build_object('id', p.id, 'full_name', p.full_name,
      'mobile', case when p.mobile is null then null
        else '••• ' || right(regexp_replace(p.mobile, '\D', '', 'g'), 4) end,
      'email', private.masked_email(p.email),
      'balance_fils', b.balance_fils, 'points', b.points)
    from public.profiles p join public.wallet_balances b on b.user_id = p.id
    where p.id = v_guest and p.user_type = 'guest');
end;
$$;
