// Edge Function: payment-webhook
// Verifica assinatura HMAC do gateway, garante idempotência via payment_events
// e chama confirm_reservation(reservationId), tratando pagamento tardio (needs_resolution).

export interface PixChargeInput {
  reservationId: string;
  amountCents: number;
  expiresAt: Date;
  payer: { fullName: string; cpf: string; email: string };
}

export interface PixCharge {
  providerPaymentId: string;
  pixQrPayload: string;
  expiresAt: string;
}

export interface WebhookEvent {
  eventId: string;
  providerPaymentId: string;
  status: 'paid' | 'expired' | 'refunded';
  amountCents: number;
  currency: 'BRL';
}

export interface PaymentProvider {
  createPixCharge(input: PixChargeInput): Promise<PixCharge>;
  verifyWebhook(headers: Headers, rawBody: string): Promise<WebhookEvent>;
  refund(providerPaymentId: string, amountCents: number): Promise<{ refundId: string; status: string }>;
}

export async function verifyHmacSignature(secret: string, rawBody: string, signatureHex: string): Promise<boolean> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const sigBuffer = await crypto.subtle.sign('HMAC', key, enc.encode(rawBody));
  const expected = Array.from(new Uint8Array(sigBuffer))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');

  if (expected.length !== signatureHex.length) return false;
  let diff = 0;
  for (let i = 0; i < expected.length; i++) {
    diff |= expected.charCodeAt(i) ^ signatureHex.charCodeAt(i);
  }
  return diff === 0;
}
