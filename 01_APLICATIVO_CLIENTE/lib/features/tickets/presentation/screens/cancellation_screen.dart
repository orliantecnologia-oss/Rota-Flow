import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';
import 'ticket_screen.dart';

final _cancellationBundleProvider = FutureProvider.autoDispose
    .family<({TicketRecord ticket, CancellationQuote quote}), String>(
        (ref, ticketId) async {
  final gateway = ref.watch(bookingGatewayProvider);
  final ticketRes = await gateway.getTicket(ticketId);
  final ticket = switch (ticketRes) {
    Success<TicketRecord>(:final value) => value,
    FailureResult<TicketRecord>(:final failure) => throw failure,
  };
  final quoteRes = await gateway.getCancellationQuote(ticketId);
  final quote = switch (quoteRes) {
    Success<CancellationQuote>(:final value) => value,
    FailureResult<CancellationQuote>(:final failure) => throw failure,
  };
  return (ticket: ticket, quote: quote);
});

/// Tela de revisão de política, retenção, estorno e confirmação de cancelamento do bilhete.
class CancellationScreen extends ConsumerStatefulWidget {
  const CancellationScreen({
    super.key,
    required this.ticketId,
  });

  final String ticketId;

  @override
  ConsumerState<CancellationScreen> createState() => _CancellationScreenState();
}

class _CancellationScreenState extends ConsumerState<CancellationScreen> {
  bool _submitting = false;
  String? _error;

  Future<void> _confirmCancel(TicketRecord ticket) async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final gateway = ref.read(bookingGatewayProvider);
    final user = ref.read(authSessionProvider) ?? gateway.defaultUser;
    final res = await gateway.requestCancellation(
      ticketId: ticket.id,
      userId: user.id,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    switch (res) {
      case FailureResult<({TicketRecord ticket, int refundCents, int retentionCents})>(
          :final failure
        ):
        unawaited(HapticFeedback.heavyImpact());
        setState(() => _error = failure.message);
      case Success<({TicketRecord ticket, int refundCents, int retentionCents})>(
          :final value
        ):
        unawaited(HapticFeedback.mediumImpact());
        ref.invalidate(myTicketsProvider);
        ref.invalidate(ticketByIdProvider(ticket.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cancelamento confirmado! Estorno previsto: ${formatCentsBrl(value.refundCents)}.',
            ),
          ),
        );
        context.go('/my-trips');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final bundleAsync = ref.watch(_cancellationBundleProvider(widget.ticketId));

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: bundleAsync.when(
        loading: () => Column(
          children: [
            AppPageHeader(title: l10n.cancelTripTitle),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: AppSkeletonCards(itemCount: 1),
              ),
            ),
          ],
        ),
        error: (_, _) => Column(
          children: [
            AppPageHeader(title: l10n.cancelTripTitle),
            Expanded(
              child: AppErrorView(
                message: l10n.ticketNotFound,
                onRetry: () =>
                    ref.invalidate(_cancellationBundleProvider(widget.ticketId)),
              ),
            ),
          ],
        ),
        data: (bundle) {
          final ticket = bundle.ticket;
          final quote = bundle.quote;

          return Column(
            children: [
              AppPageHeader(
                title: l10n.cancelTripTitle,
                subtitle:
                    '${ticket.originCity} → ${ticket.destinationCity} • ${ticket.code}',
              ),
              Expanded(
                child: CraftResponsiveWidth(
                  maxWidth: 640,
                  child: ListView(
                    padding:
                        edgeToEdgeListPadding(context, top: 14, extraBottom: 28),
                    children: [
                    // Condições de cancelamento e cálculo tabular
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(tokens.cardRadius),
                        border: Border.all(color: tokens.hairline),
                        boxShadow: tokens.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.cancellationConditionsTitle,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 14),
                          _QuoteRow(
                            label: l10n.originalAmountLabel,
                            value: formatCentsBrl(ticket.paidCents),
                          ),
                          const SizedBox(height: 8),
                          _QuoteRow(
                            label: l10n.retentionFeeLabel,
                            value: formatCentsBrl(quote.retentionCents),
                            valueColor: quote.retentionCents > 0
                                ? tokens.warning
                                : null,
                          ),
                          const Divider(height: 22),
                          _QuoteRow(
                            label: l10n.estimatedRefundLabel,
                            value: formatCentsBrl(quote.refundCents),
                            valueColor: tokens.success,
                            bold: true,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.refundEtaNote,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (!quote.allowed && quote.reason != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: tokens.dangerSurface,
                          borderRadius:
                              BorderRadius.circular(tokens.cardRadius),
                          border: Border.all(
                            color: tokens.danger.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              LucideIcons.circleAlert,
                              size: 18,
                              color: tokens.danger,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                quote.reason!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: tokens.danger,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: tokens.warningSurface,
                          borderRadius:
                              BorderRadius.circular(tokens.cardRadius),
                          border: Border.all(
                            color: tokens.warning.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              LucideIcons.triangleAlert,
                              size: 18,
                              color: tokens.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.cancellationReviewHint,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: tokens.warning),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tokens.dangerSurface,
                          borderRadius:
                              BorderRadius.circular(tokens.controlRadius),
                        ),
                        child: Text(
                          _error!,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: tokens.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    AppButton(
                      label: l10n.keepMyTripButton,
                      variant: AppButtonVariant.secondary,
                      fullWidth: true,
                      onPressed: () => context.pop(),
                    ),
                    const SizedBox(height: 10),
                    AppHoldConfirmButton(
                      label: l10n.confirmCancellationButton,
                      icon: LucideIcons.circleAlert,
                      isLoading: _submitting,
                      enabled: quote.allowed,
                      onConfirmed: quote.allowed
                          ? () => _confirmCancel(ticket)
                          : null,
                    ),
                  ],
                ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuoteRow extends StatelessWidget {
  const _QuoteRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: bold
                ? Theme.of(context).textTheme.titleSmall
                : Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: (bold
                  ? Theme.of(context).textTheme.titleMedium
                  : Theme.of(context).textTheme.bodyMedium)
              ?.copyWith(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: valueColor ?? tokens.inkPrimary,
              )
              .tabular,
        ),
      ],
    );
  }
}
