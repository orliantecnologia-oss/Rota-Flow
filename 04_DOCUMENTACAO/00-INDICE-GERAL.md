# 📚 Índice Geral — Ecossistema RotaFlow Flutter Android

Este diretório consolida a documentação técnica e visual do projeto **RotaFlow**, reconstruído em Flutter Android nativo segundo o Blueprint da **Nova Fábrica de APK v7.0** e o **Padrão SuperRap Benchmark**.

---

## 🗂️ Estrutura do Workspace (`RotaFlow_Flutter/`)

| Pasta | Finalidade |
|:------|:-----------|
| `01_APLICATIVO_CLIENTE/` | Aplicativo Flutter Android do Passageiro (Feature-First Clean Architecture) |
| `03_PAINEL_ADMIN_BACKEND/` | Migrations PostgreSQL/Supabase, Edge Functions (`payment-webhook`), seeds e roadmap do Painel Admin Web |
| `04_DOCUMENTACAO/` | Especificação de arquitetura, Design System (`DESIGN.md`) e guia de motion |
| `APKS_COMPILADOS/` | Pacotes de produção assinados (`.apk` por ABI e `.aab`) |
| `scripts/` | Automação de ícones (`generate_icons.ps1`) e build de release (`build_release.ps1`) |

---

## 📖 Documentos Disponíveis

1. [`DESIGN.md`](./DESIGN.md) — Tokens semânticos (Claro Porcelain / Escuro independente), contraste WCAG AA, tipografia e ergonomia mobile.
2. [`01-ARQUITETURA-DO-SISTEMA.md`](./01-ARQUITETURA-DO-SISTEMA.md) — Stack, arquitetura de camadas, fluxo de checkout Pix idempotente e segurança.
3. [`07-DESIGN-SYSTEM-E-MOTION-GUIDE.md`](./07-DESIGN-SYSTEM-E-MOTION-GUIDE.md) — Catálogo de microinterações, feedback háptico e acessibilidade (`disableAnimationsOf`).
