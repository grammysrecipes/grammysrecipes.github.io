alter table public.recipes drop constraint if exists recipes_category_check;
alter table public.recipes add constraint recipes_category_check check (category in ('breakfast','lunch','dinner','appetizers','dessert','cookies','sides','drinks','salads','soups'));
