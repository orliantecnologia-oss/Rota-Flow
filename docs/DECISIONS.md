# Registro de Decisões de Arquitetura (ADR) — RotaFlow

## ADR-001: Monorepo com Workspaces (`apps/passenger`, `apps/admin`, `packages/shared`)
- **Data:** 2026-12-04
- **Decisão:** Estruturar o repositório com `apps/passenger` (PWA React + Vite + TypeScript + Tailwind), `packages/shared` (schemas Zod, tipos, formatadores de dinheiro em centavos e datas em `America/Sao_Paulo`, validação de CPF) e `apps/admin` (reservado).
- **Motivo:** Permite reutilização direta de contratos, validações e tipos quando o Painel Administrativo for construído.

## ADR-002: Valores Monetários em Centavos (Inteiros) e Datas em UTC
- **Data:** 2026-12-04
- **Decisão:** Todo valor monetário é armazenado e trafegado como inteiro em centavos (`total_cents`, `base_price_cents`). Datas são armazenadas em UTC (`timestamptz`) e formatadas exclusivamente para `America/Sao_Paulo` na camada de apresentação.
- **Motivo:** Evitar erros de ponto flutuante em cálculos financeiros e inconsistências de fuso horário.

## ADR-003: Motor de Reservas com Fonte da Verdade no Servidor e Modo Demonstração (`DEMO_MODE`)
- **Data:** 2026-12-04
- **Decisão:** Todas as regras críticas (disponibilidade, hold temporário com expiração, cálculo de preço, idempotência, emissão de bilhete com QR assinado e cancelamento) ficam encapsuladas em `supabase/migrations/` (RPCs `security definer` + RLS + índices parciais únicos) e `supabase/functions/`, atrás de uma camada de serviços estável (`apps/passenger/src/services/`). Para uso em portfólio e demonstração offline/sem instância Supabase ativa, o app também suporta um motor de demonstração local fiel aos mesmos contratos, exibindo o selo **"Demonstração"** e operando com `is_demo = true`.
- **Motivo:** Garantir integridade transacional ("uma poltrona, uma venda") em produção com Supabase, ao mesmo tempo em que permite executar e demonstrar o protótipo completo imediatamente no navegador/celular.

## ADR-004: Interface `PaymentProvider` Desacoplada para Pix
- **Data:** 2026-12-04
- **Decisão:** Abstrair a criação de cobrança Pix, consulta de status, reembolso e verificação de webhook por meio da interface `PaymentProvider` (`SandboxProvider` para testes e `ProductionProvider` futuro).
- **Motivo:** Trocar de gateway de pagamento (Asaas, Mercado Pago, Efí, Pagar.me) sem alterar frontend nem regras de negócio.

## ADR-005: Identidade Visual & Design System Multi-Tenant
- **Data:** 2026-12-04
- **Decisão:** Paleta padrão RotaFlow (`#10243A` azul-marinho, `#173D59` azul profundo, `#F28C38` laranja de ação, `#F5F7FA` fundo claro, `#FFFFFF` superfícies, `#738092` texto secundário), tipografia `Inter` com `tabular-nums` para valores e horários, sobrescrevível em runtime por `tenant_settings.branding`.
- **Motivo:** Aparência de plataforma moderna de mobilidade, preparada para white-label por transportadora.
