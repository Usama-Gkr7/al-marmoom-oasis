-- Kitchen board: the kitchen marks dishes sold out (they vanish from guest and staff menus at once),
-- and each order says whether it was taken at the counter or in the guest's app. Menu items and
-- activities join Realtime so menus update the moment something sells out.

create or replace function private.order_json(p_order public.orders)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_order.id, 'number', p_order.number, 'type', p_order.type, 'status', p_order.status,
    'total_fils', p_order.total_fils, 'points', p_order.points, 'station', p_order.station,
    'queue_position', p_order.queue_position, 'created_at', p_order.created_at,
    'payment', p_order.payment, 'guest_name', p_order.guest_name,
    'at_counter', p_order.placed_by is distinct from p_order.user_id,
    'order_items', coalesce((select jsonb_agg(jsonb_build_object(
        'item_id', i.item_id, 'name', i.name, 'unit_price_fils', i.unit_price_fils,
        'quantity', i.quantity, 'minutes', i.minutes, 'art', i.art, 'photo', i.photo,
        'unit_name', i.unit_name, 'note', i.note) order by i.id)
      from public.order_items i where i.order_id = p_order.id), '[]'::jsonb));
$$;

-- Kitchen or admin: mark a dish sold out, or back on.
create function private.set_sold_out(p_item text, p_sold_out boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_item public.menu_items;
begin
  if coalesce(private.current_user_type()::text, 'guest') not in ('kitchen', 'admin') then
    perform private.app_error('FORBIDDEN', 'Only the kitchen can change stock.');
  end if;
  if p_sold_out is null then
    perform private.app_error('VALIDATION_FAILED', 'Say whether the dish is sold out.');
  end if;
  update public.menu_items set sold_out = p_sold_out where id = p_item returning * into v_item;
  if not found then
    perform private.app_error('NOT_FOUND', 'This dish does not exist.');
  end if;
  insert into public.audit_log (actor, action, target_user, details)
  values ((select auth.uid()), 'menu.sold_out', null, jsonb_build_object('item_id', v_item.id, 'sold_out', p_sold_out));
  return jsonb_build_object('id', v_item.id, 'sold_out', v_item.sold_out);
end;
$$;

revoke execute on function private.set_sold_out(text, boolean) from public, anon;
grant execute on function private.set_sold_out(text, boolean) to authenticated;
create function public.set_sold_out(p_item text, p_sold_out boolean) returns jsonb
language sql security invoker set search_path = '' as $$ select private.set_sold_out(p_item, p_sold_out); $$;
revoke execute on function public.set_sold_out(text, boolean) from public, anon;
grant execute on function public.set_sold_out(text, boolean) to authenticated;

do $$
declare
  v_table text;
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    foreach v_table in array array['menu_items', 'activities'] loop
      if not exists (select 1 from pg_publication_tables
                     where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = v_table) then
        execute format('alter publication supabase_realtime add table public.%I', v_table);
      end if;
    end loop;
  end if;
end $$;
