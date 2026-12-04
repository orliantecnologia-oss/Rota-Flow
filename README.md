# RotaFlow — Protótipo do App do Passageiro

Plataforma moderna de compra de passagens rodoviárias (vans executivas, micro-ônibus e ônibus), construída em arquitetura **multi-tenant**, **mobile-first (PWA)** e com base transacional preparada para o futuro Painel Administrativo (`apps/admin`).

## Estrutura do Monorepo

```text
RotaFlow/
├─ docs/                 # SPEC.md, DECISIONS.md, OPEN_QUESTIONS.md, API.md, OPERATIONS.md
├─ supabase/             # Migrations SQL (RLS + RBAC + RPCs), Edge Functions e Seed Demo
├─ packages/shared/      # Schemas Zod, tipos TypeScript, dinheiro em centavos, datas SP, CPF
├─ apps/passenger/       # PWA do Passageiro (React + TypeScript + Vite + Tailwind CSS)
├─ apps/admin/           # Reservado para o Painel Administrativo futuro
└─ scripts/              # Utilitários CLI (seed:trip, generate-banana-images)
```

## Como Rodar Localmente

```bash
npm install
npm run dev
```

O app iniciará em `http://localhost:5173` com o **Modo Demonstração (`is_demo = true`)** habilitado por padrão para portfólio e validação imediata de todo o fluxo (Splash → Onboarding → Login/Cadastro → Busca → Resultados → Detalhes → Mapa de Poltronas → Passageiros → Resumo/Cupom → Pix → Confirmação → Passagem Digital QR → Minhas Viagens → Cancelamento → Perfil → Ajuda).

## Scripts Úteis

- `npm run typecheck` — Verificação estrita TypeScript em todos os pacotes
- `npm run test` — Testes unitários e de concorrência/idempotência (Vitest)
- `npm run build` — Build de produção do shared + PWA
- `npm run seed:trip` — CLI para gerar novas viagens de demonstração
- `npm run images:banana` — Gera imagens via OpenRouter (requer `OPENROUTER_API_KEY`)
