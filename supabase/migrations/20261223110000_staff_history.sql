-- Staff see the guest's full email (the owner's choice, to tell guests apart), and each staff
-- member can look back over the cash top-ups and counter orders they took on any day.
-- Searches stay logged and limited to 30 a minute.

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
      'email', p.email) as g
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
      'email', p.email,
      'balance_fils', b.balance_fils, 'points', b.points)
    from public.profiles p join public.wallet_balances b on b.user_id = p.id
    where p.id = v_guest and p.user_type = 'guest');
end;
$$;

drop function private.masked_email(text);

create index orders_placed_by_created_idx on public.orders (placed_by, created_at) where placed_by is not null;

-- The cash top-ups and counter orders the caller took on one day (Dubai time), newest first, with
-- who they were for and the day's totals.
create function private.staff_history(p_day date)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_staff uuid := private.require_staff();
  v_from timestamptz;
  v_top_ups jsonb;
  v_orders jsonb;
begin
  if p_day is null or p_day not between current_date - 400 and current_date + 1 then
    perform private.app_error('VALIDATION_FAILED', 'Pick a day in the last year.');
  end if;
  v_from := p_day::timestamp at time zone 'Asia/Dubai';
  select coalesce(jsonb_agg(jsonb_build_object('id', e.id, 'created_at', e.created_at, 'amount_fils', e.paid_fils,
      'guest_name', p.full_name, 'guest_email', p.email, 'reference', e.reference) order by e.created_at desc), '[]')
    into v_top_ups
  from public.wallet_entries e join public.profiles p on p.id = e.user_id
  where e.kind = 'cash_top_up' and e.created_by = v_staff
    and e.created_at >= v_from and e.created_at < v_from + interval '1 day';
  select coalesce(jsonb_agg(private.order_json(o) || jsonb_build_object('guest_email', p.email)
      order by o.created_at desc), '[]')
    into v_orders
  from public.orders o left join public.profiles p on p.id = o.user_id
  where o.placed_by = v_staff and o.user_id is distinct from v_staff
    and o.created_at >= v_from and o.created_at < v_from + interval '1 day';
  return jsonb_build_object('day', p_day, 'top_ups', v_top_ups, 'orders', v_orders);
end;
$$;

revoke execute on function private.staff_history(date) from public, anon;
grant execute on function private.staff_history(date) to authenticated;
create function public.staff_history(p_day date) returns jsonb
language sql security invoker set search_path = '' as $$ select private.staff_history(p_day); $$;
revoke execute on function public.staff_history(date) from public, anon;
grant execute on function public.staff_history(date) to authenticated;
