# Operações, Segurança e Deploy — RotaFlow

## Variáveis de Ambiente
Consulte `.env.example` na raiz do repositório. Segredos (`SUPABASE_SERVICE_ROLE_KEY`, `QR_SIGNING_SECRET`, `PAYMENT_WEBHOOK_SECRET`, `OPENROUTER_API_KEY`) nunca devem ser expostos no bundle do cliente (`VITE_*`).

## Deploy na Vercel (PWA do Passageiro)
O repositório já inclui [vercel.json](../vercel.json) na raiz do monorepo com suporte a rotas SPA (`BrowserRouter`), headers PWA (`sw.js`, `manifest.webmanifest`) e segurança.

1. Acesse [vercel.com/new](https://vercel.com/new) e importe o repositório `orliantecnologia-oss/Rota-Flow`.
2. Mantenha o **Root Directory** na raiz (`.`) — o `vercel.json` já aponta o build para `npm run build` e a saída para `apps/passenger/dist`.
3. *(Opcional)* Adicione as variáveis de ambiente (`VITE_DEMO_MODE=true`, ou `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY` quando conectar o Supabase) e clique em **Deploy**.

## Backups e Retenção
- **Banco de Dados (Supabase/PostgreSQL):** Backups diários automáticos com Point-in-Time Recovery (PITR) habilitado antes da entrada em produção.
- **LGPD:** Solicitações de exclusão anonimizam dados pessoais em `profiles` (`full_name`, `cpf`, `phone`, `birth_date`) mantendo apenas registros financeiros obrigatórios por legislação fiscal.

## Observabilidade Recomendada
- Monitorar falhas de `holdSeats` (conflitos de poltrona), expiração de reservas (`expire_stale_holds`), webhooks rejeitados por assinatura inválida e reservas em `needs_resolution` (pagamento tardio).
