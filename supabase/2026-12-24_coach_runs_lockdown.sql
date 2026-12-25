-- Speakeasy: only the coach function may write coach_runs (2026-12-24)
-- Run once in the Supabase SQL Editor, AFTER deploying the matching version of
-- supabase/functions/coach. The older function writes this table as the signed-in
-- user, so running this first would stop grading until the function is deployed.
-- Safe to re-run.

begin;

drop policy if exists "insert own coach runs" on public.coach_runs;

-- Users keep read access to their own rows, and nothing else.
revoke all on public.coach_runs from anon, authenticated;
grant select on public.coach_runs to authenticated;

-- The function writes with the service role.
grant select, insert on public.coach_runs to service_role;
grant usage, select on sequence public.coach_runs_id_seq to service_role;
revoke all on sequence public.coach_runs_id_seq from anon, authenticated;

-- A real run is never dated in the future, and such a row would count against
-- the daily caps until that date passes.
delete from public.coach_runs where created_at > now() + interval '5 minutes';

commit;

-- Check: the first two should be false, the third true.
select has_table_privilege('authenticated', 'public.coach_runs', 'insert') as user_can_insert,
       has_table_privilege('anon', 'public.coach_runs', 'insert')          as anon_can_insert,
       has_table_privilege('service_role', 'public.coach_runs', 'insert')  as function_can_insert;
