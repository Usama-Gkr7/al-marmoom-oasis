-- Live order tracking, Photo card: the update also carries the photo (or illustration) of the first
-- dish or ride in the order, so the Android card can show the real picture next to the countdown.
-- photo is a photo built into the app (a name such as 'karak') or an admin upload (an https URL).
create or replace function public.claim_live_order_push(p_order uuid)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_order public.orders;
  v_wants boolean;
  v_first public.order_items;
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

  select * into v_first from public.order_items i where i.order_id = v_order.id order by i.id limit 1;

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
                       from public.order_items i where i.order_id = v_order.id), ''),
    'photo', v_first.photo,
    'art', v_first.art);
end;
$$;

revoke execute on function public.claim_live_order_push(uuid) from public, anon, authenticated;
grant execute on function public.claim_live_order_push(uuid) to service_role;
