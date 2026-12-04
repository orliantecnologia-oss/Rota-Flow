-- Seed de Demonstração RotaFlow (is_demo = true)
-- Cria 1 tenant demo, cidades/pontos reais, 2 layouts (van 15 lugares e ônibus 44 lugares),
-- rotas Itaperuna <-> Campos <-> Rio de Janeiro, viagens dos próximos 30 dias e cupons.

insert into public.tenants (id, name, slug, legal_name, document, status, is_demo)
values (
  '11111111-1111-4111-8111-111111111111',
  'RotaFlow Express (Demonstração)',
  'rotaflow-express',
  'RotaFlow Mobilidade Demo Ltda',
  '00000000000191',
  'active',
  true
) on conflict (slug) do nothing;

insert into public.tenant_settings (tenant_id, seat_hold_minutes, convenience_fee_cents, support_whatsapp)
values (
  '11111111-1111-4111-8111-111111111111',
  10,
  0,
  '5522999990000'
) on conflict (tenant_id) do nothing;

insert into public.coupons (tenant_id, code, discount_type, discount_value, max_uses, valid_until, is_demo)
values
  ('11111111-1111-4111-8111-111111111111', 'ROTA10', 'percent', 10, 500, now() + interval '180 days', true),
  ('11111111-1111-4111-8111-111111111111', 'BEMVINDO', 'fixed_cents', 1500, 200, now() + interval '180 days', true)
on conflict (tenant_id, code) do nothing;
