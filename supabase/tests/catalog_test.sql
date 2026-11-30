begin;
create extension if not exists pgtap with schema extensions;
select plan(15);

-- The seeded catalog matches the spec (§5, §14.1).
select results_eq(
  $$ select slug from public.stores order by sort_order $$,
  $$ values ('ua-cafeteria'), ('mini-market'), ('pharmacy'), ('printing-office'), ('bookstore') $$,
  'the campus has exactly the five stores of the spec, in display order'
);

select results_eq(
  $$ select slug from public.stores where kind = 'print' $$,
  $$ values ('printing-office') $$,
  'only the printing office opens the print job builder instead of a menu'
);

select is_empty(
  $$ select s.slug from public.stores s
     where s.kind = 'catalog' and not exists (select 1 from public.menu_items i where i.store_id = s.id) $$,
  'every menu store has items to order'
);

select is_empty(
  $$ select name from public.menu_items where image_url !~ '^https://images\.unsplash\.com/photo-'
     union all
     select name from public.stores where image_url !~ '^https://images\.unsplash\.com/photo-' $$,
  'every store and item has a real photo URL'
);

select is_empty(
  $$ select i.name from public.menu_items i join public.stores s on s.id = i.store_id
     where s.slug = 'ua-cafeteria' and i.calories is null $$,
  'every cafeteria item lists its nutrition facts'
);

select results_eq(
  $$ select distinct i.served_on_isodow from public.menu_items i
     join public.menu_categories c on c.id = i.category_id
     where c.name = 'Plat du Jour' order by 1 $$,
  $$ values (1::smallint), (2::smallint), (3::smallint), (4::smallint) $$,
  'Plat du Jour rotates Monday to Thursday'
);

select results_eq(
  $$ select distinct i.served_on_isodow from public.menu_items i
     join public.menu_categories c on c.id = i.category_id
     where c.name = 'Friday Buffet' $$,
  $$ values (5::smallint) $$,
  'the buffet boxes are served on Friday'
);

select results_eq(
  $$ select i.name, (i.price_usd * a.points_per_usd)::int
     from public.menu_items i cross join public.app_settings a
     where i.name in ('Lebanese Coffee', 'Zaatar Manousheh', 'Malak-Style Tawook Sandwich')
     order by i.name $$,
  $$ values ('Lebanese Coffee', 1500), ('Malak-Style Tawook Sandwich', 4500), ('Zaatar Manousheh', 2000) $$,
  'points prices match the spec examples (1,000 pts = $1)'
);

select is(
  (select (7.50 * lbp_per_usd)::bigint from public.app_settings),
  671250::bigint,
  '$7.50 is 671,250 L.L. at the configured rate'
);

-- Integrity.
select throws_ok(
  $$ insert into public.menu_items (store_id, category_id, name, description, image_url, price_usd, sort_order)
     select (select id from public.stores where slug = 'bookstore'), c.id, 'Wrong Store Item', 'x',
            'https://images.unsplash.com/photo-1', 1.00, 99
     from public.menu_categories c join public.stores s on s.id = c.store_id
     where s.slug = 'ua-cafeteria' limit 1 $$,
  '23503',
  null,
  'an item cannot be filed under another store''s category'
);

select throws_ok(
  $$ insert into public.menu_items (store_id, category_id, name, description, image_url, price_usd, calories, sort_order)
     select c.store_id, c.id, 'Half Nutrition Item', 'x', 'https://images.unsplash.com/photo-1', 1.00, 100, 99
     from public.menu_categories c limit 1 $$,
  '23514',
  null,
  'nutrition facts are all given or all left out'
);

-- Access: anyone may browse; nobody outside the backend may change the catalog.
select table_privs_are(
  'public', 'menu_items', 'anon', array['SELECT'],
  'app users can only read the catalog through the API'
);

set local role anon;

select isnt_empty(
  $$ select 1 from public.menu_items $$,
  'signed-out visitors can browse menus'
);

select throws_ok(
  $$ insert into public.stores (slug, name, description, image_url, building_id, opens_at, closes_at, avg_prep_minutes, sort_order)
     values ('fake', 'Fake', 'x', 'https://images.unsplash.com/photo-1', 'ADMIN', '08:00', '17:00', 5, 9) $$,
  '42501',
  null,
  'visitors cannot add stores'
);

update public.menu_items set price_usd = 0.01 where name = 'Lebanese Coffee';
reset role;

select is(
  (select price_usd from public.menu_items where name = 'Lebanese Coffee'),
  1.50::numeric,
  'visitors cannot change prices'
);

select * from finish();
rollback;
