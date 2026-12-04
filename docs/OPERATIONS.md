# Operações, Segurança e Deploy — RotaFlow

## Variáveis de Ambiente
Consulte `.env.example` na raiz do repositório. Segredos (`SUPABASE_SERVICE_ROLE_KEY`, `QR_SIGNING_SECRET`, `PAYMENT_WEBHOOK_SECRET`, `OPENROUTER_API_KEY`) nunca devem ser expostos no bundle do cliente (`VITE_*`).

## Backups e Retenção
- **Banco de Dados (Supabase/PostgreSQL):** Backups diários automáticos com Point-in-Time Recovery (PITR) habilitado antes da entrada em produção.
- **LGPD:** Solicitações de exclusão anonimizam dados pessoais em `profiles` (`full_name`, `cpf`, `phone`, `birth_date`) mantendo apenas registros financeiros obrigatórios por legislação fiscal.

## Observabilidade Recomendada
- Monitorar falhas de `holdSeats` (conflitos de poltrona), expiração de reservas (`expire_stale_holds`), webhooks rejeitados por assinatura inválida e reservas em `needs_resolution` (pagamento tardio).
