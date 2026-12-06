import 'package:intl/intl.dart';

/// Política de cancelamento aplicada ao cálculo de reembolso.
class CancellationPolicyConfig {
  const CancellationPolicyConfig({
    required this.freeCancelHoursBefore,
    required this.retentionPercentAfterFreeWindow,
    required this.cutoffHoursBefore,
    required this.summaryText,
  });

  /// Horas antes do embarque com cancelamento 100% gratuito.
  final int freeCancelHoursBefore;

  /// Percentual de retenção após a janela gratuita.
  final int retentionPercentAfterFreeWindow;

  /// Prazo limite antes do embarque em que cancelamentos são aceitos.
  final int cutoffHoursBefore;

  /// Texto explicativo da política.
  final String summaryText;
}

/// Resultado da simulação de cancelamento.
class CancellationQuote {
  const CancellationQuote({
    required this.allowed,
    required this.retentionCents,
    required this.refundCents,
    this.reason,
  });

  /// Indica se o cancelamento ainda é permitido dentro da janela.
  final bool allowed;

  /// Valor retido em centavos inteiros.
  final int retentionCents;

  /// Valor a ser estornado via Pix em centavos inteiros.
  final int refundCents;

  /// Motivo caso o cancelamento não seja permitido.
  final String? reason;
}

final NumberFormat _brlFormat = NumberFormat.currency(
  locale: 'pt_BR',
  symbol: r'R$',
  decimalDigits: 2,
);

/// Valida que o valor monetário em centavos é um inteiro não-negativo.
int assertIntegerCents(int value, [String fieldName = 'amountCents']) {
  if (value < 0) {
    throw RangeError.value(value, fieldName, 'Valor em centavos não pode ser negativo.');
  }
  return value;
}

/// Formata um valor inteiro em centavos para moeda BRL localizada (`R$ 89,90`).
String formatCentsBrl(int cents) {
  final safeCents = cents < 0 ? 0 : cents;
  return _brlFormat.format(safeCents / 100);
}

/// Calcula o desconto percentual em centavos inteiros.
int calculatePercentDiscountCents(int totalCents, int percent) {
  assertIntegerCents(totalCents, 'totalCents');
  if (percent <= 0) return 0;
  if (percent >= 100) return totalCents;
  return ((totalCents * percent) / 100).round();
}

/// Calcula retenção e reembolso em centavos inteiros conforme política do tenant.
CancellationQuote calculateCancellationRefundCents({
  required int paidCents,
  required double hoursUntilDeparture,
  required CancellationPolicyConfig policy,
}) {
  assertIntegerCents(paidCents, 'paidCents');

  if (hoursUntilDeparture < policy.cutoffHoursBefore) {
    return CancellationQuote(
      allowed: false,
      retentionCents: paidCents,
      refundCents: 0,
      reason:
          'Cancelamento indisponível com menos de ${policy.cutoffHoursBefore}h de antecedência.',
    );
  }

  if (hoursUntilDeparture >= policy.freeCancelHoursBefore) {
    return CancellationQuote(
      allowed: true,
      retentionCents: 0,
      refundCents: paidCents,
    );
  }

  final retentionCents =
      ((paidCents * policy.retentionPercentAfterFreeWindow) / 100).round();
  final refundCents = (paidCents - retentionCents).clamp(0, paidCents);

  return CancellationQuote(
    allowed: true,
    retentionCents: retentionCents,
    refundCents: refundCents,
  );
}
