-- Admin adjusts a guest's points: adds some (a welcome gift, a goodwill gesture) or takes some back
-- (added by mistake). Points live in the append-only points ledger, so an adjustment is a new
-- 'adjustment' line, never an edit. A reason is required, the total never goes below zero, a key
-- makes a retry count once, and every adjustment leaves an audit row.

create function private.admin_adjust_points(p_user uuid, p_points integer, p_reason text, p_idempotency_key text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_reason text := btrim(coalesce(p_reason, ''));
  v_before bigint;
  v_id bigint;
begin
  if not (select private.is_admin()) then
    perform private.app_error('FORBIDDEN', 'Only an admin can change points.');
  end if;
  if p_points is null or p_points = 0 then
    perform private.app_error('VALIDATION_FAILED', 'Enter how many points to add or remove.');
  end if;
  if abs(p_points) > 1000000 then
    perform private.app_error('VALIDATION_FAILED', 'That is more points than one change allows.');
  end if;
  if char_length(v_reason) < 2 or char_length(v_reason) > 150 then
    perform private.app_error('VALIDATION_FAILED', 'Say why, for the records (up to 150 characters).');
  end if;
  if p_idempotency_key is null or char_length(p_idempotency_key) not between 8 and 96 then
    perform private.app_error('VALIDATION_FAILED', 'Missing request key.');
  end if;
  if not exists (select 1 from public.profiles where id = p_user and user_type = 'guest') then
    perform private.app_error('NOT_FOUND', 'This guest does not exist.');
  end if;

  -- One change to this guest's points at a time, so two removals can never both pass the zero check.
  perform pg_advisory_xact_lock(hashtextextended('points:' || p_user::text, 0));
  select coalesce(sum(points), 0) into v_before from public.points_entries where user_id = p_user;

  -- A retry with the same key changes nothing and reports the current total.
  if exists (select 1 from public.points_entries where user_id = p_user and idempotency_key = 'adm:' || p_idempotency_key) then
    return jsonb_build_object('user_id', p_user, 'points', v_before, 'change', 0);
  end if;
  if v_before + p_points < 0 then
    perform private.app_error('VALIDATION_FAILED', 'This guest has only ' || v_before || ' points to remove.');
  end if;

  insert into public.points_entries (user_id, kind, points, reference, idempotency_key, created_by)
  values (p_user, 'adjustment', p_points, 'Adjusted by Al Marmoom: ' || v_reason, 'adm:' || p_idempotency_key, v_actor)
  returning id into v_id;
  insert into public.audit_log (actor, action, target_user, details)
  values (v_actor, 'points.adjust', p_user,
    jsonb_build_object('points', p_points, 'reason', v_reason, 'from', v_before, 'to', v_before + p_points, 'entry', v_id));

  return jsonb_build_object('user_id', p_user, 'points', v_before + p_points, 'change', p_points);
end;
$$;

revoke execute on function private.admin_adjust_points(uuid, integer, text, text) from public, anon;
grant execute on function private.admin_adjust_points(uuid, integer, text, text) to authenticated;

create function public.admin_adjust_points(p_user uuid, p_points integer, p_reason text, p_idempotency_key text)
returns jsonb
language sql security invoker set search_path = ''
as $$ select private.admin_adjust_points(p_user, p_points, p_reason, p_idempotency_key); $$;

revoke execute on function public.admin_adjust_points(uuid, integer, text, text) from public, anon;
grant execute on function public.admin_adjust_points(uuid, integer, text, text) to authenticated;
