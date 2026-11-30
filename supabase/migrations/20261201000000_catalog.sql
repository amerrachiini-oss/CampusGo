-- Store catalog: campus buildings, the five stores, their menu categories and items, and the
-- price settings that turn every USD price into L.L. and loyalty points.

create table public.app_settings (
  id boolean primary key default true check (id),
  lbp_per_usd integer not null check (lbp_per_usd > 0),
  points_per_usd integer not null check (points_per_usd > 0),
  updated_at timestamptz not null default now()
);
comment on table public.app_settings is 'Single row. Prices are stored in USD; L.L. = USD x lbp_per_usd, points = USD x points_per_usd.';

create table public.buildings (
  id text primary key check (id ~ '^[A-Z0-9_]+$'),
  name text not null unique,
  sort_order smallint not null
);

create table public.stores (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]+$'),
  kind text not null default 'catalog' check (kind in ('catalog', 'print')),
  name text not null,
  description text not null,
  image_url text not null check (image_url ~ '^https://'),
  building_id text not null references public.buildings (id),
  opens_at time not null,
  closes_at time not null,
  avg_prep_minutes smallint not null check (avg_prep_minutes > 0),
  sort_order smallint not null,
  check (closes_at > opens_at)
);
comment on column public.stores.kind is 'catalog: menu of items; print: the print job builder.';
comment on column public.stores.opens_at is 'Campus local time (Asia/Beirut).';
create index stores_building_idx on public.stores (building_id);

create table public.menu_categories (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  name text not null,
  sort_order smallint not null,
  unique (store_id, name),
  unique (id, store_id)
);
create index menu_categories_store_idx on public.menu_categories (store_id, sort_order);

create table public.menu_items (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  category_id uuid not null,
  name text not null,
  description text not null,
  image_url text not null check (image_url ~ '^https://'),
  price_usd numeric(10, 2) not null check (price_usd > 0),
  calories smallint check (calories >= 0),
  protein_g numeric(5, 1) check (protein_g >= 0),
  carbs_g numeric(5, 1) check (carbs_g >= 0),
  fat_g numeric(5, 1) check (fat_g >= 0),
  served_on_isodow smallint check (served_on_isodow between 1 and 7),
  in_stock boolean not null default true,
  sort_order smallint not null,
  unique (store_id, name),
  foreign key (category_id, store_id) references public.menu_categories (id, store_id) on delete cascade,
  check (
    (calories is null) = (protein_g is null)
    and (protein_g is null) = (carbs_g is null)
    and (carbs_g is null) = (fat_g is null)
  )
);
comment on column public.menu_items.served_on_isodow is 'Day the item is served (1 = Monday ... 7 = Sunday); null = every day.';
create index menu_items_store_category_idx on public.menu_items (store_id, category_id, sort_order);

alter table public.app_settings enable row level security;
alter table public.buildings enable row level security;
alter table public.stores enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;

-- The Data API only sees tables with explicit grants; the catalog is read-only for app users.
revoke all on public.app_settings, public.buildings, public.stores, public.menu_categories, public.menu_items
  from anon, authenticated;
grant select on public.app_settings, public.buildings, public.stores, public.menu_categories, public.menu_items
  to anon, authenticated;
grant all on public.app_settings, public.buildings, public.stores, public.menu_categories, public.menu_items
  to service_role;

create policy "price settings are readable by everyone" on public.app_settings
  for select to anon, authenticated using (true);
create policy "buildings are readable by everyone" on public.buildings
  for select to anon, authenticated using (true);
create policy "stores are readable by everyone" on public.stores
  for select to anon, authenticated using (true);
create policy "menu categories are readable by everyone" on public.menu_categories
  for select to anon, authenticated using (true);
create policy "menu items are readable by everyone" on public.menu_items
  for select to anon, authenticated using (true);
