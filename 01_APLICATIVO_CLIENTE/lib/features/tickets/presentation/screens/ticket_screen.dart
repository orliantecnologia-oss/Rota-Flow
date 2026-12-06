import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/exports.dart';

final ticketByIdProvider =
    FutureProvider.autoDispose.family<TicketRecord, String>(
        (ref, ticketId) async {
  ref.watch(myTicketsProvider);
  final res = await ref.watch(bookingGatewayProvider).getTicket(ticketId);
  return switch (res) {
    Success<TicketRecord>(:final value) => value,
    FailureResult<TicketRecord>(:final failure) => throw failure,
  };
});

/// Cartão de embarque digital com QR Code oficial, modo alto contraste e cancelamento.
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({
    super.key,
    required this.ticketId,
  });

  final String ticketId;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  bool _highContrast = false;

  Future<void> _shareTicket(TicketRecord ticket) async {
    unawaited(HapticFeedback.lightImpact());
    final msg = 'Passagem RotaFlow ${ticket.code}\n'
        '${ticket.originCity} → ${ticket.destinationCity}\n'
        'Embarque: ${formatDateSp(ticket.departsAt)} às ${formatTimeSp(ticket.departsAt)}\n'
        'Passageiro: ${ticket.passengerName} • Poltrona ${ticket.seatLabel}\n'
        'Local: ${ticket.boardingStopName}';
    await SharePlus.instance.share(ShareParams(text: msg));
  }

  Future<void> _saveTicketSummary(TicketRecord ticket) async {
    unawaited(HapticFeedback.mediumImpact());
    await Clipboard.setData(
      ClipboardData(
        text: '${ticket.code} • ${ticket.originCity}→${ticket.destinationCity} '
            '(${formatDateSp(ticket.departsAt)} ${formatTimeSp(ticket.departsAt)}) • '
            'Poltrona ${ticket.seatLabel}',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Dados do bilhete salvos para consulta rápida no embarque.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final ticketAsync = ref.watch(ticketByIdProvider(widget.ticketId));

    return Scaffold(
      backgroundColor: _highContrast ? Colors.white : tokens.canvas,
      body: ticketAsync.when(
        loading: () => Column(
          children: [
            AppPageHeader(title: l10n.ticketTitle),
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
            AppPageHeader(title: l10n.ticketTitle),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppEmptyState(
                    icon: LucideIcons.ticket,
                    title: l10n.ticketNotFound,
                    subtitle: l10n.noTripsInTabSubtitle,
                    actionLabel: l10n.viewMyTripsButton,
                    onAction: () => context.go('/my-trips'),
                  ),
                ),
              ),
            ),
          ],
        ),
        data: (ticket) {
          final now = DateTime.now().toUtc();
          final canCancel = ticket.status == TicketStatus.valid &&
              ticket.departsAt.isAfter(now);
          final cardBg = _highContrast ? Colors.white : tokens.surface;
          final inkPrimary =
              _highContrast ? const Color(0xFF0F172A) : tokens.inkPrimary;
          final inkSecondary =
              _highContrast ? const Color(0xFF475569) : tokens.inkMuted;

          return Column(
            children: [
              AppPageHeader(
                title: l10n.ticketTitle,
                subtitle: ticket.code,
                rightAction: IconButton(
                  tooltip: l10n.highBrightnessTooltip,
                  constraints:
                      const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(
                    _highContrast ? LucideIcons.sunDim : LucideIcons.sun,
                    size: 20,
                    color: _highContrast
                        ? const Color(0xFFC2410C)
                        : tokens.inkPrimary,
                  ),
                  onPressed: () {
                    unawaited(HapticFeedback.selectionClick());
                    setState(() => _highContrast = !_highContrast);
                  },
                ),
              ),
              Expanded(
                child: CraftResponsiveWidth(
                  maxWidth: 640,
                  child: ListView(
                  padding:
                      edgeToEdgeListPadding(context, top: 14, extraBottom: 32),
                  children: [
                    // Cartão de embarque estilo bilhete rodoviário perfurado
                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: _highContrast
                              ? const Color(0xFFCBD5E1)
                              : tokens.hairline,
                        ),
                        boxShadow: tokens.cardShadow,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Faixa superior Navy da transportadora
                          Container(
                            color: const Color(0xFF10243A),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                const RotaFlowLogo(
                                  variant: RotaFlowLogoVariant.light,
                                  size: RotaFlowLogoSize.sm,
                                ),
                                const Spacer(),
                                _TicketStatusPill(status: ticket.status),
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${ticket.originCity} → ${ticket.destinationCity}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(color: inkPrimary),
                                ),
                                const SizedBox(height: 16),

                                // Matriz tabular de dados essenciais
                                Row(
                                  children: [
                                    Expanded(
                                      child: _PassField(
                                        label: l10n.dateLabel,
                                        value: formatDateSp(ticket.departsAt),
                                        inkPrimary: inkPrimary,
                                        inkSecondary: inkSecondary,
                                        tabular: true,
                                      ),
                                    ),
                                    Expanded(
                                      child: _PassField(
                                        label: l10n.boardingTimeLabel,
                                        value: formatTimeSp(ticket.departsAt),
                                        inkPrimary: inkPrimary,
                                        inkSecondary: inkSecondary,
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _PassField(
                                        label: l10n.seatLabel,
                                        value: ticket.seatLabel,
                                        inkPrimary: inkPrimary,
                                        inkSecondary: inkSecondary,
                                        tabular: true,
                                        highlight: true,
                                      ),
                                    ),
                                    Expanded(
                                      child: _PassField(
                                        label: l10n.ticketNumberLabel,
                                        value: ticket.code,
                                        inkPrimary: inkPrimary,
                                        inkSecondary: inkSecondary,
                                        tabular: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                _PassField(
                                  label: l10n.passengerLabel,
                                  value:
                                      '${ticket.passengerName} • CPF ${ticket.passengerCpfMasked}',
                                  inkPrimary: inkPrimary,
                                  inkSecondary: inkSecondary,
                                ),
                                const SizedBox(height: 12),
                                _PassField(
                                  label: l10n.vehicleAndStopLabel,
                                  value:
                                      '${ticket.categoryLabel} • ${ticket.boardingStopName}',
                                  inkPrimary: inkPrimary,
                                  inkSecondary: inkSecondary,
                                ),
                              ],
                            ),
                          ),

                          // Divisor perfurado de bilhete
                          _PerforatedTicketDivider(
                            background: _highContrast
                                ? Colors.white
                                : tokens.canvas,
                            lineColor: _highContrast
                                ? const Color(0xFFCBD5E1)
                                : tokens.hairline,
                          ),

                          // Área do QR Code de embarque
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                            child: ticket.status == TicketStatus.cancelled
                                ? Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: tokens.dangerSurface,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          LucideIcons.ban,
                                          size: 30,
                                          color: tokens.danger,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          l10n.ticketCancelledTitle,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(color: tokens.danger),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.ticketCancelledDesc,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(color: tokens.danger),
                                        ),
                                      ],
                                    ),
                                  )
                                : Column(
                                    children: [
                                      Semantics(
                                        image: true,
                                        label:
                                            'QR Code de embarque do bilhete ${ticket.code}',
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            border: Border.all(
                                              color: const Color(0xFFE2E8F0),
                                            ),
                                          ),
                                          child: QrImageView(
                                            data: ticket.qrToken,
                                            version: QrVersions.auto,
                                            size: 176,
                                            backgroundColor: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        l10n.presentQrInstruction,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: inkSecondary),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Ações de utilidade: Salvar e Compartilhar
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: l10n.saveTicketButton,
                            icon: LucideIcons.bookmarkCheck,
                            variant: AppButtonVariant.outline,
                            onPressed: () => _saveTicketSummary(ticket),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppButton(
                            label: l10n.shareButton,
                            icon: LucideIcons.share2,
                            variant: AppButtonVariant.secondary,
                            onPressed: () => _shareTicket(ticket),
                          ),
                        ),
                      ],
                    ),

                    if (canCancel) ...[
                      const SizedBox(height: 10),
                      AppButton(
                        label: l10n.requestCancellationButton,
                        icon: LucideIcons.circleX,
                        variant: AppButtonVariant.ghost,
                        fullWidth: true,
                        onPressed: () => unawaited(
                          context.push('/tickets/${ticket.id}/cancel'),
                        ),
                      ),
                    ],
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

class _TicketStatusPill extends StatelessWidget {
  const _TicketStatusPill({required this.status});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (String text, Color bg, Color fg) = switch (status) {
      TicketStatus.valid => (
          l10n.statusConfirmed,
          const Color(0xFF16A34A),
          Colors.white,
        ),
      TicketStatus.used => (
          l10n.statusUsed,
          const Color(0xFF475569),
          Colors.white,
        ),
      TicketStatus.cancelled => (
          l10n.statusCancelled,
          const Color(0xFFDC2626),
          Colors.white,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _PassField extends StatelessWidget {
  const _PassField({
    required this.label,
    required this.value,
    required this.inkPrimary,
    required this.inkSecondary,
    this.tabular = false,
    this.highlight = false,
  });

  final String label;
  final String value;
  final Color inkPrimary;
  final Color inkSecondary;
  final bool tabular;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final style = (highlight
            ? Theme.of(context).textTheme.titleMedium
            : Theme.of(context).textTheme.bodyMedium)
        ?.copyWith(
      color: inkPrimary,
      fontWeight: highlight ? FontWeight.w800 : FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(color: inkSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: tabular ? style?.tabular : style,
        ),
      ],
    );
  }
}

class _PerforatedTicketDivider extends StatelessWidget {
  const _PerforatedTicketDivider({
    required this.background,
    required this.lineColor,
  });

  final Color background;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          Container(
            width: 12,
            height: 24,
            decoration: BoxDecoration(
              color: background,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(12),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dashCount = (constraints.maxWidth / 10).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < dashCount; i++)
                      Container(
                        width: 5,
                        height: 1.4,
                        color: lineColor,
                      ),
                  ],
                );
              },
            ),
          ),
          Container(
            width: 12,
            height: 24,
            decoration: BoxDecoration(
              color: background,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
