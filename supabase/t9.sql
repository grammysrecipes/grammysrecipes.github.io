-- Grammy's Recipes, T9: log for the "Read a recipe card" function's rate limit (30 per hour per user).
-- Only the Edge Function (service role) reads or writes it. Safe to run more than once.

create table if not exists public.read_card_log (
  id          bigint generated always as identity primary key,
  user_id     uuid        not null,
  created_at  timestamptz not null default now()
);
create index if not exists read_card_log_user_time_idx on public.read_card_log (user_id, created_at desc);

alter table public.read_card_log enable row level security;
-- No policies on purpose: the website (anon / authenticated) can't see or change this table.
revoke all on public.read_card_log from anon, authenticated;

-- Housekeeping (optional, run now and then with the service role):
--   delete from public.read_card_log where created_at < now() - interval '30 days';

select 'ok' as t9;
