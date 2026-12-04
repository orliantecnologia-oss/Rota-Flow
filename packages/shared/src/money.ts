/**
 * Utilitários financeiros em centavos inteiros.
 * Regra permanente: dinheiro SEMPRE em centavos (inteiros), nunca float.
 */

export function assertIntegerCents(value: number, fieldName = 'amountCents'): number {
  if (!Number.isInteger(value) || value < 0) {
    throw new RangeError(`${fieldName} deve ser um inteiro não-negativo em centavos. Recebido: ${value}`);
  }
  return value;
}

export function formatCentsBRL(cents: number): string {
  const safeCents = Number.isFinite(cents) ? Math.round(cents) : 0;
  return new Intl.NumberFormat('pt-BR', {
    style: 'currency',
    currency: 'BRL',
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  }).format(safeCents / 100);
}

export function calculatePercentDiscountCents(totalCents: number, percent: number): number {
  assertIntegerCents(totalCents, 'totalCents');
  if (percent <= 0) return 0;
  if (percent >= 100) return totalCents;
  return Math.round((totalCents * percent) / 100);
}

export interface CancellationPolicy {
  freeCancelHoursBefore: number;
  retentionPercentAfterFreeWindow: number;
  cutoffHoursBefore: number;
}

export function calculateCancellationRefundCents(
  paidCents: number,
  hoursUntilDeparture: number,
  policy: CancellationPolicy,
): { allowed: boolean; retentionCents: number; refundCents: number; reason?: string } {
  assertIntegerCents(paidCents, 'paidCents');

  if (hoursUntilDeparture < policy.cutoffHoursBefore) {
    return {
      allowed: false,
      retentionCents: paidCents,
      refundCents: 0,
      reason: `Cancelamento indisponível com menos de ${policy.cutoffHoursBefore}h de antecedência.`,
    };
  }

  if (hoursUntilDeparture >= policy.freeCancelHoursBefore) {
    return {
      allowed: true,
      retentionCents: 0,
      refundCents: paidCents,
    };
  }

  const retentionCents = Math.round((paidCents * policy.retentionPercentAfterFreeWindow) / 100);
  const refundCents = Math.max(0, paidCents - retentionCents);

  return {
    allowed: true,
    retentionCents,
    refundCents,
  };
}
