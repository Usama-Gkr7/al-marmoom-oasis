-- The review sign-in functions run with the caller's rights (project rule: no security definer in
-- public). Only service_role may call them, so it gets the table access they need.
alter function public.review_sign_in_begin(integer) security invoker;
alter function public.review_sign_in_succeeded(bigint) security invoker;
grant select, insert, update, delete on private.review_sign_in_attempts to service_role;
grant usage on sequence private.review_sign_in_attempts_id_seq to service_role;
