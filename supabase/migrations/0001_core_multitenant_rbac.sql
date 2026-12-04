-- Fase 1: Núcleo multiempresa, RBAC, auditoria e RLS
create extension if not exists "pgcrypto";

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- 1. Tenants
create table public.tenants (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  legal_name text not null,
  document text not null,
  status text not null default 'active' check (status in ('active', 'suspended', 'archived')),
  is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger trg_tenants_updated_at
  before update on public.tenants
  for each row execute function public.set_updated_at();

-- 2. Configurações por tenant (tema, bloqueio, política de cancelamento, feature flags)
create table public.tenant_settings (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null unique references public.tenants(id) on delete cascade,
  branding jsonb not null default '{
    "brandName": "RotaFlow",
    "tagline": "Sua próxima viagem começa aqui.",
    "primaryColor": "#10243A",
    "secondaryColor": "#173D59",
    "accentColor": "#F28C38",
    "surfaceBgColor": "#F5F7FA",
    "logoUrl": null
  }'::jsonb,
  seat_hold_minutes integer not null default 10 check (seat_hold_minutes between 1 and 60),
  convenience_fee_cents integer not null default 0 check (convenience_fee_cents >= 0),
  cancellation_policy jsonb not null default '{
    "freeCancelHoursBefore": 24,
    "retentionPercentAfterFreeWindow": 20,
    "cutoffHoursBefore": 2,
    "summaryText": "Cancelamento gratuito até 24h antes. Entre 24h e 2h antes, retenção de 20%."
  }'::jsonb,
  features jsonb not null default '{
    "online_sales": true,
    "seat_selection": true,
    "coupons": true,
    "loyalty": false,
    "boarding": false
  }'::jsonb,
  support_whatsapp text not null default '5522999990000',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger trg_tenant_settings_updated_at
  before update on public.tenant_settings
  for each row execute function public.set_updated_at();

-- 3. Perfis de usuários (auth.users)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  tenant_id uuid not null references public.tenants(id) on delete restrict,
  full_name text not null,
  cpf text not null,
  phone text not null,
  birth_date date,
  consent_at timestamptz not null default now(),
  consent_version text not null default 'v1.0',
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, cpf)
);

create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- 4. RBAC (Papéis e Permissões preparados para o Painel Administrativo)
create table public.roles (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (
    name in ('owner', 'ops_manager', 'agent', 'finance', 'driver', 'boarding_inspector', 'passenger')
  ),
  description text not null,
  created_at timestamptz not null default now()
);

create table public.permissions (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  description text not null,
  created_at timestamptz not null default now()
);

create table public.role_permissions (
  role_id uuid not null references public.roles(id) on delete cascade,
  permission_id uuid not null references public.permissions(id) on delete cascade,
  primary key (role_id, permission_id)
);

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  role_id uuid not null references public.roles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, tenant_id, role_id)
);

-- 5. Auditoria
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  actor_id uuid,
  entity text not null,
  entity_id uuid not null,
  action text not null,
  before jsonb,
  after jsonb,
  at timestamptz not null default now()
);

-- Funções auxiliares de segurança e RLS
create or replace function public.current_tenant_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select tenant_id from public.profiles where id = auth.uid() limit 1;
$$;

create or replace function public.has_permission(p_permission text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.user_roles ur
    join public.role_permissions rp on rp.role_id = ur.role_id
    join public.permissions p on p.id = rp.permission_id
    where ur.user_id = auth.uid()
      and ur.tenant_id = public.current_tenant_id()
      and p.code = p_permission
  );
$$;

-- RLS obrigatória em todas as tabelas
alter table public.tenants enable row level security;
alter table public.tenant_settings enable row level security;
alter table public.profiles enable row level security;
alter table public.roles enable row level security;
alter table public.permissions enable row level security;
alter table public.role_permissions enable row level security;
alter table public.user_roles enable row level security;
alter table public.audit_logs enable row level security;

create policy "tenants_public_read_active" on public.tenants
  for select using (status = 'active');

create policy "tenant_settings_public_read" on public.tenant_settings
  for select using (
    exists (select 1 from public.tenants t where t.id = tenant_id and t.status = 'active')
  );

create policy "profiles_own_read" on public.profiles
  for select using (id = auth.uid());

create policy "profiles_own_update" on public.profiles
  for update using (id = auth.uid()) with check (id = auth.uid());

create policy "user_roles_own_read" on public.user_roles
  for select using (user_id = auth.uid() and tenant_id = public.current_tenant_id());

create policy "audit_logs_admin_read" on public.audit_logs
  for select using (tenant_id = public.current_tenant_id() and public.has_permission('audit.read'));

-- Seed inicial de papéis e permissões
insert into public.roles (name, description) values
  ('owner', 'Proprietário da transportadora'),
  ('ops_manager', 'Gerente de operações e viagens'),
  ('agent', 'Agente de atendimento e PDV'),
  ('finance', 'Financeiro e conciliação'),
  ('driver', 'Motorista'),
  ('boarding_inspector', 'Fiscal de embarque'),
  ('passenger', 'Passageiro');

insert into public.permissions (code, description) values
  ('trips.write', 'Criar, editar e publicar viagens'),
  ('routes.write', 'Gerenciar rotas e paradas'),
  ('vehicles.write', 'Gerenciar veículos e mapas de poltronas'),
  ('reservations.read_all', 'Consultar todas as reservas do tenant'),
  ('finance.read', 'Visualizar relatórios financeiros'),
  ('audit.read', 'Visualizar trilha de auditoria'),
  ('tickets.buy', 'Comprar passagens');
