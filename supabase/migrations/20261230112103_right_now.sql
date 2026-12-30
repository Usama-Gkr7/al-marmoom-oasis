-- "Right now" on Explore: the kitchen's usual wait and how many riders or hands are in line for each
-- ride, tour and henna session. Counts only (no names, order numbers or amounts), so any signed-in
-- user may read them; guests cannot read other guests' orders, hence the definer function.

create function private.right_now()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'kitchen_minutes', private.setting_number('food_prep_minutes', 15)::integer,
    'kitchen_open', (select count(*) from public.orders o where o.type = 'food' and o.status in ('paid', 'cooking')),
    'queues', coalesce((
      select jsonb_agg(jsonb_build_object(
          'activity_id', a.id,
          'waiting', (select coalesce(sum(i.quantity), 0) from public.orders o
                      join public.order_items i on i.order_id = o.id
                      where o.activity_id = a.id and o.status = 'paid'))
        order by a.sort_order)
      from public.activities a
      where a.active), '[]'::jsonb));
$$;

revoke execute on function private.right_now() from public, anon;
grant execute on function private.right_now() to authenticated;

create function public.right_now() returns jsonb
language sql security invoker set search_path = '' as $$ select private.right_now(); $$;

revoke execute on function public.right_now() from public, anon;
grant execute on function public.right_now() to authenticated;
