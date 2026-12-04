# Contratos de API e RPCs — RotaFlow

Todos os contratos são validados com **Zod** (`packages/shared/src/schemas.ts`), trafegam valores monetários em **centavos inteiros** e datas em **UTC**.

| Operação | Tipo | Responsabilidade |
| :--- | :--- | :--- |
| `searchTrips(params)` | Leitura | Filtra viagens `published`, futuras, por origem, destino, data (SP) e vagas. |
| `getTripDetails(tripId)` | Leitura | Retorna detalhes da viagem, veículo, comodidades, paradas e política de cancelamento. |
| `getSeatMap(tripId)` | Leitura | Calcula no servidor o estado atual (`available`, `held`, `sold`, `blocked`) ignorando holds expirados. |
| `holdSeats(tripId, seatIds)` | RPC Transacional | Bloqueia poltronas por `seat_hold_minutes` (tudo ou nada). |
| `releaseHold(tripId)` | RPC | Libera bloqueio ativo do usuário ao voltar ou desistir. |
| `createReservation(input)` | RPC Idempotente | Valida holds, aplica cupom e calcula `total_cents` exclusivamente no servidor. |
| `createPixPayment(reservationId)` | Edge Function | Gera cobrança Pix via `PaymentProvider` com expiração <= expiração do hold. |
| `paymentWebhook(headers, body)` | Edge Function | Verifica assinatura HMAC, garante idempotência via `payment_events` e confirma reserva. |
| `listMyTickets() / getTicket(id)` | Leitura (RLS) | Retorna apenas bilhetes do próprio comprador autenticado. |
| `requestCancellation(ticketId)` | RPC | Calcula retenção/reembolso conforme `tenant_settings.cancellation_policy`, invalida QR e registra auditoria. |
