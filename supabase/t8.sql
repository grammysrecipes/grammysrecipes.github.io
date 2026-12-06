-- Grammy's Recipes, T8: soft delete + full edit history.
-- Run after schema.sql. Safe to run more than once.

-- 1. Soft delete: a deleted recipe keeps its row, with the time it was deleted.
alter table public.recipes add column if not exists deleted_at timestamptz;
create index if not exists recipes_deleted_at_idx on public.recipes (deleted_at);

-- 2. Who can read what:
--    visitors (anon) only see recipes that are not deleted;
--    the family (authenticated) sees everything, so "Recently deleted" can offer Restore.
drop policy if exists "Anyone can read recipes" on public.recipes;
drop policy if exists "Anyone can read live recipes" on public.recipes;
create policy "Anyone can read live recipes" on public.recipes
  for select to anon using (deleted_at is null);

drop policy if exists "Family can read all recipes" on public.recipes;
create policy "Family can read all recipes" on public.recipes
  for select to authenticated using (true);

-- (insert / update / delete policies from schema.sql stay as they are: authenticated only.)

-- 3. History: every UPDATE or DELETE saves the row as it was just before, so any past
--    version can be put back.
create table if not exists public.recipe_history (
  id          bigint generated always as identity primary key,
  recipe_id   text        not null,
  op          text        not null check (op in ('UPDATE', 'DELETE')),
  old_row     jsonb       not null,
  changed_at  timestamptz not null default now(),
  changed_by  uuid        default auth.uid()
);
create index if not exists recipe_history_recipe_idx on public.recipe_history (recipe_id, changed_at desc);

alter table public.recipe_history enable row level security;

revoke all on public.recipe_history from anon;

drop policy if exists "Family can read history" on public.recipe_history;
create policy "Family can read history" on public.recipe_history
  for select to authenticated using (true);

drop policy if exists "Family can add history" on public.recipe_history;
create policy "Family can add history" on public.recipe_history
  for insert to authenticated with check (true);
-- No update or delete policies: history is append-only from the website.

create or replace function public.log_recipe_history() returns trigger
language plpgsql set search_path = '' as $$
begin
  -- Skip updates that change nothing but the timestamp.
  if tg_op = 'UPDATE' and (to_jsonb(new) - 'updated_at') = (to_jsonb(old) - 'updated_at') then
    return null;
  end if;
  insert into public.recipe_history (recipe_id, op, old_row) values (old.id, tg_op, to_jsonb(old));
  return null;
end $$;

drop trigger if exists recipes_history on public.recipes;
create trigger recipes_history after update or delete on public.recipes
  for each row execute function public.log_recipe_history();

-- Handy queries for Claude (run with the service role, not from the website):
--   Restore a past version:
--     select id, op, changed_at, old_row->>'name' from public.recipe_history where recipe_id = 's12' order by changed_at desc;
--     update public.recipes r set (category, name, servings, time, note, dish_image, ingredients, steps, deleted_at) =
--       (select h.old_row->>'category', h.old_row->>'name', h.old_row->>'servings', h.old_row->>'time', h.old_row->>'note',
--               h.old_row->>'dish_image', h.old_row->'ingredients', h.old_row->'steps', null
--          from public.recipe_history h where h.id = <history id>)
--      where r.id = 's12';
--   Clear out recipes deleted more than 30 days ago:
--     delete from public.recipes where deleted_at < now() - interval '30 days';

select 'ok' as t8;
