import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import '../utils/display_extensions.dart';
import 'l10n_ext.dart';

/// Barra de progresso das 4 etapas do checkout (Poltronas → Passageiros → Resumo → Pix).
class CheckoutStepper extends StatelessWidget {
  const CheckoutStepper({
    super.key,
    required this.currentStep,
  });

  /// Etapa ativa (`1` a `4`).
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final steps = [
      l10n.stepperSeats,
      l10n.stepperPassengers,
      l10n.stepperSummary,
      l10n.stepperPayment,
    ];

    return Semantics(
      container: true,
      excludeSemantics: true,
      label:
          'Etapa $currentStep de ${steps.length}: ${steps[(currentStep - 1).clamp(0, steps.length - 1)]}',
      child: Container(
        color: tokens.surface,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              Expanded(
                child: _StepPill(
                  index: i + 1,
                  label: steps[i],
                  isCurrent: currentStep == i + 1,
                  isCompleted: currentStep > i + 1,
                ),
              ),
              if (i < steps.length - 1)
                Container(
                  width: 8,
                  height: 2,
                  color: currentStep > i + 1 ? tokens.accentCta : tokens.hairline,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.index,
    required this.label,
    required this.isCurrent,
    required this.isCompleted,
  });

  final int index;
  final String label;
  final bool isCurrent;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    final Color circleBg;
    final Color circleFg;
    if (isCurrent) {
      circleBg = tokens.accentCta;
      circleFg = tokens.onAccentCta;
    } else if (isCompleted) {
      circleBg = tokens.brandPrimary;
      circleFg = tokens.onBrandPrimary;
    } else {
      circleBg = tokens.surfaceMuted;
      circleFg = tokens.inkMuted;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: circleBg,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$index',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: circleFg, fontWeight: FontWeight.w800)
                .tabular,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isCurrent ? tokens.inkPrimary : tokens.inkMuted,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
