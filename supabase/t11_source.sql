-- Grammy's Recipes: "Who is it from?" field. Safe to run more than once.
alter table public.recipes add column if not exists source text not null default '' check (char_length(source) <= 80);
select 'ok' as t11;
