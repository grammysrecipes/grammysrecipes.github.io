-- Grammy's Recipes, T8b: only the family account can change anything. Safe to re-run.
create or replace function public.is_family() returns boolean
language sql stable set search_path = '' as $$
  select coalesce(auth.uid() = 'ad4e068a-c928-40d8-8e14-58a8b71f3057'::uuid, false)
$$;

-- Recipes
drop policy if exists "Anyone can read recipes" on public.recipes;
drop policy if exists "Anyone can read live recipes" on public.recipes;
create policy "Anyone can read live recipes" on public.recipes
  for select to anon, authenticated using (deleted_at is null);

drop policy if exists "Family can read all recipes" on public.recipes;
create policy "Family can read all recipes" on public.recipes
  for select to authenticated using ((select public.is_family()));

drop policy if exists "Family can add recipes" on public.recipes;
create policy "Family can add recipes" on public.recipes
  for insert to authenticated with check ((select public.is_family()));

drop policy if exists "Family can edit recipes" on public.recipes;
create policy "Family can edit recipes" on public.recipes
  for update to authenticated using ((select public.is_family())) with check ((select public.is_family()));

-- No hard deletes from the website: soft delete only.
drop policy if exists "Family can delete recipes" on public.recipes;

-- History: written only by the trigger (owner rights), read only by the family.
drop policy if exists "Family can add history" on public.recipe_history;
drop policy if exists "Family can read history" on public.recipe_history;
create policy "Family can read history" on public.recipe_history
  for select to authenticated using ((select public.is_family()));

create or replace function public.log_recipe_history() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and (to_jsonb(new) - 'updated_at') = (to_jsonb(old) - 'updated_at') then
    return null;
  end if;
  insert into public.recipe_history (recipe_id, op, old_row, changed_by)
    values (old.id, tg_op, to_jsonb(old), auth.uid());
  return null;
end $$;
revoke all on function public.log_recipe_history() from public, anon, authenticated;

-- Photos
drop policy if exists "Family can upload photos" on storage.objects;
create policy "Family can upload photos" on storage.objects
  for insert to authenticated with check (bucket_id = 'photos' and (select public.is_family()));

drop policy if exists "Family can replace photos" on storage.objects;
create policy "Family can replace photos" on storage.objects
  for update to authenticated using (bucket_id = 'photos' and (select public.is_family()));

drop policy if exists "Family can delete photos" on storage.objects;
create policy "Family can delete photos" on storage.objects
  for delete to authenticated using (bucket_id = 'photos' and (select public.is_family()));

select (select count(*) from auth.users) as users, 'ok' as t8b;
