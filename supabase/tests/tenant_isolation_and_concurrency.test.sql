-- Testes SQL de isolamento entre tenants e integridade de reserva
-- Executar em ambiente Supabase local de testes (`supabase test db`).

begin;

-- 1. Verifica se RLS está habilitada em todas as tabelas de negócio
do $$
declare
  v_table text;
begin
  for v_table in
    select tablename from pg_tables
    where schemaname = 'public'
      and tablename in (
        'tenants', 'tenant_settings', 'profiles', 'reservations',
        'seat_holds', 'tickets', 'payments', 'audit_logs'
      )
  loop
    if not exists (
      select 1 from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public' and c.relname = v_table and c.relrowsecurity = true
    ) then
      raise exception 'RLS desabilitada na tabela %', v_table;
    end if;
  end loop;
end;
$$;

-- 2. Verifica existência dos índices únicos de proteção contra venda duplicada
do $$
begin
  if not exists (select 1 from pg_indexes where indexname = 'uq_seat_active_hold') then
    raise exception 'Índice uq_seat_active_hold ausente';
  end if;
  if not exists (select 1 from pg_indexes where indexname = 'uq_ticket_seat_valid') then
    raise exception 'Índice uq_ticket_seat_valid ausente';
  end if;
end;
$$;

rollback;
