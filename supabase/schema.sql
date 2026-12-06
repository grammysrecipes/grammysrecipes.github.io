-- Grammy's Recipes: database setup
create table if not exists public.recipes (
  id          text primary key,
  category    text not null check (category in ('breakfast','lunch','dinner','appetizers','dessert','drinks','salads','soups')),
  name        text not null check (char_length(name) between 1 and 200),
  servings    text not null default '',
  time        text not null default '',
  note        text not null default '',
  dish_image  text not null default '',
  ingredients jsonb not null default '[]'::jsonb,
  steps       jsonb not null default '[]'::jsonb,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

alter table public.recipes enable row level security;

drop policy if exists "Anyone can read recipes" on public.recipes;
create policy "Anyone can read recipes" on public.recipes
  for select to anon, authenticated using (true);

drop policy if exists "Family can add recipes" on public.recipes;
create policy "Family can add recipes" on public.recipes
  for insert to authenticated with check (true);

drop policy if exists "Family can edit recipes" on public.recipes;
create policy "Family can edit recipes" on public.recipes
  for update to authenticated using (true) with check (true);

drop policy if exists "Family can delete recipes" on public.recipes;
create policy "Family can delete recipes" on public.recipes
  for delete to authenticated using (true);

create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;

drop trigger if exists recipes_touch on public.recipes;
create trigger recipes_touch before update on public.recipes
  for each row execute function public.touch_updated_at();

-- Photo storage: public to view, family to upload
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

drop policy if exists "Family can upload photos" on storage.objects;
create policy "Family can upload photos" on storage.objects
  for insert to authenticated with check (bucket_id = 'photos');

drop policy if exists "Family can replace photos" on storage.objects;
create policy "Family can replace photos" on storage.objects
  for update to authenticated using (bucket_id = 'photos');

drop policy if exists "Family can delete photos" on storage.objects;
create policy "Family can delete photos" on storage.objects
  for delete to authenticated using (bucket_id = 'photos');

select 'ok' as setup;
