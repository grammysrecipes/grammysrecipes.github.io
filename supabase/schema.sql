-- Grammy's Recipes: database setup
create table if not exists public.recipes (
  id          text primary key,
  category    text not null check (category in ('breakfast','lunch','dinner','appetizers','dessert','cookies','sides','drinks','salads','soups')),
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
-- (Read rules live in t8b_hardening.sql: visitors see only non-deleted recipes.)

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

-- Access rules (who can read/write) live in t8b_hardening.sql. Run it after this file.
select 'ok' as setup;
