-- Fase 2: Catálogo operacional (somente leitura para o passageiro) + snapshot de poltronas
create table public.locations (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  city text not null,
  state char(2) not null,
  image_url text,
  is_popular boolean not null default false,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.stops (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  location_id uuid not null references public.locations(id) on delete cascade,
  name text not null,
  address text not null,
  lat double precision,
  lng double precision,
  instructions text,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.routes (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null,
  active boolean not null default true,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.route_stops (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  route_id uuid not null references public.routes(id) on delete cascade,
  stop_id uuid not null references public.stops(id) on delete restrict,
  position integer not null,
  offset_minutes integer not null default 0,
  allows_boarding boolean not null default true,
  allows_alighting boolean not null default true,
  unique (route_id, position)
);

create table public.vehicle_layouts (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null,
  type text not null check (type in ('van', 'micro', 'bus')),
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.vehicle_layout_seats (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  layout_id uuid not null references public.vehicle_layouts(id) on delete cascade,
  label text not null,
  row integer not null,
  col integer not null,
  deck integer not null default 1,
  is_accessible boolean not null default false,
  is_blocked boolean not null default false,
  unique (layout_id, label)
);

create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  plate text not null,
  model text not null,
  layout_id uuid not null references public.vehicle_layouts(id) on delete restrict,
  capacity integer not null check (capacity > 0),
  amenities text[] not null default array['Ar-condicionado', 'Wi-Fi', 'Tomada USB'],
  baggage_allowance text not null default '1 mala de até 23kg + 1 bagagem de mão',
  status text not null default 'active' check (status in ('active', 'maintenance', 'inactive')),
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.trips (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  route_id uuid not null references public.routes(id) on delete restrict,
  vehicle_id uuid not null references public.vehicles(id) on delete restrict,
  departs_at timestamptz not null,
  arrives_at timestamptz not null,
  status text not null default 'draft' check (status in ('draft', 'published', 'sales_suspended', 'cancelled', 'completed')),
  base_price_cents integer not null check (base_price_cents >= 0),
  category text not null,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.trip_seats (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  trip_id uuid not null references public.trips(id) on delete cascade,
  label text not null,
  row integer not null,
  col integer not null,
  deck integer not null default 1,
  is_accessible boolean not null default false,
  is_blocked boolean not null default false,
  unique (trip_id, label)
);

-- Regra do PRD: trip_seats copia o mapa do layout no momento da criação da viagem.
-- Alterar o layout depois NÃO altera viagens já criadas.
create or replace function public.snapshot_trip_seats_from_layout()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_layout_id uuid;
begin
  select layout_id into v_layout_id from public.vehicles where id = new.vehicle_id;

  insert into public.trip_seats (tenant_id, trip_id, label, row, col, deck, is_accessible, is_blocked)
  select new.tenant_id, new.id, vls.label, vls.row, vls.col, vls.deck, vls.is_accessible, vls.is_blocked
  from public.vehicle_layout_seats vls
  where vls.layout_id = v_layout_id;

  return new;
end;
$$;

create trigger trg_trips_snapshot_seats
  after insert on public.trips
  for each row execute function public.snapshot_trip_seats_from_layout();

-- RLS em todo catálogo (somente leitura de dados publicados para o passageiro)
alter table public.locations enable row level security;
alter table public.stops enable row level security;
alter table public.routes enable row level security;
alter table public.route_stops enable row level security;
alter table public.vehicle_layouts enable row level security;
alter table public.vehicle_layout_seats enable row level security;
alter table public.vehicles enable row level security;
alter table public.trips enable row level security;
alter table public.trip_seats enable row level security;

create policy "locations_public_read" on public.locations for select using (true);
create policy "stops_public_read" on public.stops for select using (true);
create policy "routes_public_read" on public.routes for select using (active = true);
create policy "route_stops_public_read" on public.route_stops for select using (true);
create policy "vehicles_public_read" on public.vehicles for select using (status = 'active');
create policy "trips_public_read_published" on public.trips
  for select using (status = 'published' and departs_at > now());
create policy "trip_seats_public_read" on public.trip_seats
  for select using (
    exists (select 1 from public.trips t where t.id = trip_id and t.status = 'published')
  );
