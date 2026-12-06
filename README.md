# RotaFlow — App do Passageiro (Flutter Web & Android)

Aplicativo completo de busca de viagens rodoviárias, mapa interativo de poltronas e emissão/embarque de bilhetes digitais via Pix, construído em **Flutter 3.x** (Feature-First Clean Architecture), preparado para **Android Release** e **deploy contínuo na Vercel (Flutter Web)**.

---

## Estrutura do Repositório

```text
Rota-Flow/
├── 01_APLICATIVO_CLIENTE/      # App Flutter Web & Android (br.com.rotaflow.rotaflow_app)
├── 03_PAINEL_ADMIN_BACKEND/    # Migrations SQL Supabase, Edge Function Pix e ADMIN_ROADMAP.md
├── 04_DOCUMENTACAO/            # DESIGN.md, arquitetura do sistema e guia de motion
├── scripts/                    # Automação Vercel (vercel_install.sh / vercel_build.sh) e release Android
├── vercel.json                 # Configuração pronta de build, SPA routing e headers para Vercel
└── README.md
```

---

## Deploy na Vercel (Web)

O repositório já possui [vercel.json](./vercel.json), [scripts/vercel_install.sh](./scripts/vercel_install.sh) e [scripts/vercel_build.sh](./scripts/vercel_build.sh) configurados para instalar automaticamente o SDK estável do Flutter no container Linux da Vercel, gerar traduções (`gen-l10n`) e publicar `01_APLICATIVO_CLIENTE/build/web`.

1. No painel da **Vercel**, importe o repositório `orliantecnologia-oss/Rota-Flow` mantendo o diretório raiz (`.`).
2. As configurações do `vercel.json` serão detectadas automaticamente:
   - **Framework Preset:** `Other` (`null`)
   - **Install Command:** `bash scripts/vercel_install.sh`
   - **Build Command:** `bash scripts/vercel_build.sh`
   - **Output Directory:** `01_APLICATIVO_CLIENTE/build/web`
3. *(Opcional)* Variáveis de ambiente em **Project Settings → Environment Variables** (sem defini-las, o app opera em modo demonstração local completo):
   - `APP_ENV` (`production`)
   - `SUPABASE_URL` (URL pública do projeto Supabase)
   - `SUPABASE_ANON_KEY` (Chave anônima pública do Supabase)
   - `TENANT_SLUG` (`rotaflow-express`)

---

## Execução e Build Local (Flutter Web & Android)

```bash
cd 01_APLICATIVO_CLIENTE

# Verificação estática e suíte de testes
flutter analyze
flutter test

# Rodar localmente na Web
flutter run -d chrome --dart-define-from-file=.env.development.json

# Build Web Release local
flutter build web --release --dart-define-from-file=.env.production.json
```

Para build Android Release local (APKs por ABI e AAB), utilize o script `scripts/build_release.ps1` (requer `android/key.properties` e `.jks` locais — protegidos pelo `.gitignore`).

Consulte detalhes de arquitetura e design em [04_DOCUMENTACAO/00-INDICE-GERAL.md](./04_DOCUMENTACAO/00-INDICE-GERAL.md).
