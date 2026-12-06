-- Fase 5, 6 e 7: Reservas, Holds, Pagamentos, Bilhetes, Cupons e Constraints
create table public.coupons (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  code text not null,
  discount_type text not null check (discount_type in ('percent', 'fixed_cents')),
  discount_value integer not null check (discount_value > 0),
  max_uses integer,
  uses_count integer not null default 0,
  valid_until timestamptz not null,
  active boolean not null default true,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  unique (tenant_id, code)
);

create table public.seat_holds (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  trip_id uuid not null references public.trips(id) on delete cascade,
  trip_seat_id uuid not null references public.trip_seats(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  expires_at timestamptz not null,
  status text not null default 'active' check (status in ('active', 'released', 'converted')),
  created_at timestamptz not null default now()
);

-- Garantia no banco: uma poltrona só pode ter UM bloqueio ativo por vez
create unique index uq_seat_active_hold
  on public.seat_holds (trip_seat_id)
  where status = 'active';

create table public.reservations (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  buyer_id uuid not null references auth.users(id) on delete restrict,
  trip_id uuid not null references public.trips(id) on delete restrict,
  status text not null default 'started' check (
    status in ('started', 'awaiting_payment', 'confirmed', 'expired', 'cancelled', 'refunded', 'completed', 'needs_resolution')
  ),
  total_cents integer not null check (total_cents >= 0),
  discount_cents integer not null default 0 check (discount_cents >= 0),
  coupon_id uuid references public.coupons(id) on delete set null,
  idempotency_key text not null,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, idempotency_key)
);

create trigger trg_reservations_updated_at
  before update on public.reservations
  for each row execute function public.set_updated_at();

create table public.reservation_passengers (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  reservation_id uuid not null references public.reservations(id) on delete cascade,
  trip_seat_id uuid not null references public.trip_seats(id) on delete restrict,
  full_name text not null,
  document text not null,
  birth_date date,
  boarding_stop_id uuid not null references public.stops(id) on delete restrict,
  alighting_stop_id uuid not null references public.stops(id) on delete restrict,
  price_cents integer not null check (price_cents >= 0)
);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  reservation_id uuid not null references public.reservations(id) on delete cascade,
  provider text not null,
  provider_payment_id text not null,
  method text not null default 'pix',
  status text not null default 'pending' check (status in ('pending', 'paid', 'expired', 'refunded')),
  amount_cents integer not null check (amount_cents >= 0),
  pix_qr_payload text not null,
  expires_at timestamptz not null,
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.payment_events (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  provider text not null,
  event_id text not null unique,
  payload jsonb not null,
  processed_at timestamptz not null default now()
);

create table public.tickets (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  reservation_passenger_id uuid not null references public.reservation_passengers(id) on delete restrict,
  trip_seat_id uuid not null references public.trip_seats(id) on delete restrict,
  code text not null unique,
  status text not null default 'valid' check (status in ('valid', 'used', 'cancelled')),
  qr_token text not null,
  issued_at timestamptz not null default now(),
  is_demo boolean not null default false
);

-- Garantia no banco: uma poltrona só pode ter UM bilhete válido ou utilizado
create unique index uq_ticket_seat_valid
  on public.tickets (trip_seat_id)
  where status in ('valid', 'used');

create table public.refunds (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  payment_id uuid not null references public.payments(id) on delete restrict,
  amount_cents integer not null check (amount_cents >= 0),
  status text not null default 'pending' check (status in ('pending', 'processed', 'failed')),
  reason text not null,
  created_at timestamptz not null default now()
);

-- RLS estrita: passageiro lê/escreve apenas os próprios dados do mesmo tenant
alter table public.coupons enable row level security;
alter table public.seat_holds enable row level security;
alter table public.reservations enable row level security;
alter table public.reservation_passengers enable row level security;
alter table public.payments enable row level security;
alter table public.payment_events enable row level security;
alter table public.tickets enable row level security;
alter table public.refunds enable row level security;

create policy "coupons_read_active" on public.coupons
  for select using (active = true and valid_until > now());

create policy "seat_holds_own" on public.seat_holds
  for select using (user_id = auth.uid() and tenant_id = public.current_tenant_id());

create policy "reservations_own" on public.reservations
  for select using (buyer_id = auth.uid() and tenant_id = public.current_tenant_id());

create policy "reservation_passengers_own" on public.reservation_passengers
  for select using (
    exists (
      select 1 from public.reservations r
      where r.id = reservation_id and r.buyer_id = auth.uid() and r.tenant_id = public.current_tenant_id()
    )
  );

create policy "payments_own" on public.payments
  for select using (
    exists (
      select 1 from public.reservations r
      where r.id = reservation_id and r.buyer_id = auth.uid() and r.tenant_id = public.current_tenant_id()
    )
  );

create policy "tickets_own" on public.tickets
  for select using (
    exists (
      select 1 from public.reservation_passengers rp
      join public.reservations r on r.id = rp.reservation_id
      where rp.id = reservation_passenger_id and r.buyer_id = auth.uid() and r.tenant_id = public.current_tenant_id()
    )
  );

-- RPC transacional: hold_seats (tudo ou nada)
create or replace function public.hold_seats(
  p_trip_id uuid,
  p_seat_ids uuid[]
)
returns setof public.seat_holds
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_trip record;
  v_hold_minutes integer;
  v_seat_id uuid;
  v_expires timestamptz;
begin
  if v_user_id is null then
    raise exception 'Usuário não autenticado';
  end if;

  select * into v_trip from public.trips where id = p_trip_id and status = 'published' and departs_at > now();
  if not found then
    raise exception 'Viagem indisponível para venda';
  end if;

  select seat_hold_minutes into v_hold_minutes from public.tenant_settings where tenant_id = v_trip.tenant_id;
  v_hold_minutes := coalesce(v_hold_minutes, 10);
  v_expires := now() + make_interval(mins => v_hold_minutes);

  -- Libera holds expirados antes de tentar reservar
  update public.seat_holds
  set status = 'released'
  where trip_id = p_trip_id and status = 'active' and expires_at <= now();

  foreach v_seat_id in array p_seat_ids loop
    if exists (select 1 from public.trip_seats where id = v_seat_id and (trip_id <> p_trip_id or is_blocked)) then
      raise exception 'Poltrona bloqueada ou inválida';
    end if;

    if exists (select 1 from public.tickets where trip_seat_id = v_seat_id and status in ('valid', 'used')) then
      raise exception 'Poltrona indisponível';
    end if;

    insert into public.seat_holds (tenant_id, trip_id, trip_seat_id, user_id, expires_at, status)
    values (v_trip.tenant_id, p_trip_id, v_seat_id, v_user_id, v_expires, 'active');
  end loop;

  insert into public.audit_logs (tenant_id, actor_id, entity, entity_id, action, after)
  values (v_trip.tenant_id, v_user_id, 'seat_holds', p_trip_id, 'hold_seats', jsonb_build_object('seat_ids', p_seat_ids));

  return query
    select * from public.seat_holds
    where trip_id = p_trip_id and user_id = v_user_id and status = 'active' and trip_seat_id = any(p_seat_ids);
end;
$$;

-- Job de expiração de holds e reservas vencidas
create or replace function public.expire_stale_holds()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer;
begin
  with expired_holds as (
    update public.seat_holds
    set status = 'released'
    where status = 'active' and expires_at <= now()
    returning id, tenant_id
  )
  select count(*) into v_count from expired_holds;

  update public.reservations r
  set status = 'expired'
  where r.status = 'awaiting_payment'
    and exists (
      select 1 from public.payments p
      where p.reservation_id = r.id and p.status = 'pending' and p.expires_at <= now()
    );

  return v_count;
end;
$$;
