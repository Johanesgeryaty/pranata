create or replace function public.consume_usage_quota(
  p_user_id uuid,
  p_counter text,
  p_user_limit integer,
  p_global_limit integer default null
) returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  current_day date := (now() at time zone 'utc')::date;
  current_user_count integer;
  global_count bigint;
begin
  if p_counter not in ('chat_count', 'doc_count', 'polish_count') or p_user_limit < 1
     or (p_global_limit is not null and p_global_limit < 1) then
    raise exception 'invalid quota parameters';
  end if;

  -- A shared daily lock serializes both global checks and per-user reservations.
  perform pg_advisory_xact_lock(hashtext('pranata_usage_quota'), current_day - date '2000-01-01');
  insert into public.usage_counters (user_id, day) values (p_user_id, current_day)
    on conflict (user_id, day) do nothing;

  execute format('select %I from public.usage_counters where user_id = $1 and day = $2 for update', p_counter)
    into current_user_count using p_user_id, current_day;
  if current_user_count >= p_user_limit then return 'user_quota'; end if;

  if p_global_limit is not null then
    select coalesce(sum(chat_count + doc_count + polish_count), 0) into global_count
      from public.usage_counters where day = current_day;
    if global_count >= p_global_limit then return 'global_quota'; end if;
  end if;

  execute format('update public.usage_counters set %I = %I + 1 where user_id = $1 and day = $2', p_counter, p_counter)
    using p_user_id, current_day;
  return 'allowed';
end;
$$;

revoke all on function public.consume_usage_quota(uuid, text, integer, integer) from public, anon, authenticated;
grant execute on function public.consume_usage_quota(uuid, text, integer, integer) to service_role;
