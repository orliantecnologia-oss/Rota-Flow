import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

/// Tela de celebração e resumo após emissão dos bilhetes digitais.
class ConfirmationScreen extends ConsumerStatefulWidget {
  const ConfirmationScreen({super.key});

  @override
  ConsumerState<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends ConsumerState<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _badgeController;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _badgeController = AnimationController.unbounded(vsync: this);
    // Nunca animar de scale(0): iniciar em 0.88 com mola física calibrada (bounce 0.22)
    _scaleAnim = _badgeController.drive(
      Tween<double>(begin: 0.88, end: 1.0),
    );
    unawaited(
      _badgeController.animateWith(
        SpringSimulation(AppMotion.delightSpring, 0.0, 1.0, 0.0),
      ),
    );
    unawaited(HapticFeedback.mediumImpact());
  }

  @override
  void dispose() {
    _badgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final tickets = ref.watch(checkoutSessionProvider).confirmedTickets;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (tickets.isEmpty) {
      return Scaffold(
        backgroundColor: tokens.canvas,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AppEmptyState(
              icon: LucideIcons.ticket,
              title: l10n.confirmationHeadline,
              subtitle: l10n.confirmationSubtitle,
              actionLabel: l10n.viewMyTripsButton,
              onAction: () => context.go('/my-trips'),
            ),
          ),
        ),
      );
    }

    final primary = tickets.first;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final topInset = MediaQuery.viewPaddingOf(context).top;

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: CraftResponsiveWidth(
        maxWidth: 640,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            topInset + 28,
            20,
            bottomInset + 28,
          ),
          children: [
            Center(
              child: ScaleTransition(
                scale: reduceMotion
                    ? const AlwaysStoppedAnimation<double>(1.0)
                    : _scaleAnim,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: tokens.successSurface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: tokens.success.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    LucideIcons.circleCheck,
                    size: 44,
                    color: tokens.success,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.confirmationHeadline,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.confirmationSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.inkMuted,
                  ),
            ),
            const SizedBox(height: 24),

            for (final ticket in tickets) ...[
            Container(
              key: ValueKey('confirmed_${ticket.id}'),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          ticket.code,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                color: tokens.accentText,
                                fontWeight: FontWeight.w800,
                              )
                              .tabular,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.successSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.statusConfirmed,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: tokens.success,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: l10n.routeLabel,
                    value: '${ticket.originCity} → ${ticket.destinationCity}',
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    label: l10n.dateTimeLabel,
                    value:
                        '${formatDateSp(ticket.departsAt)} • ${formatTimeSp(ticket.departsAt)}',
                    tabular: true,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    label: l10n.passengerLabel,
                    value: ticket.passengerName,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    label: l10n.seatLabel,
                    value: ticket.seatLabel,
                    tabular: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          const SizedBox(height: 12),
          AppButton(
            label: l10n.viewMyTicketButton,
            icon: LucideIcons.ticket,
            fullWidth: true,
            onPressed: () {
              final id = primary.id;
              ref.read(checkoutSessionProvider.notifier).reset();
              context.go('/tickets/$id');
            },
          ),
          const SizedBox(height: 10),
          AppButton(
            label: l10n.backToHomeButton,
            variant: AppButtonVariant.outline,
            fullWidth: true,
            onPressed: () {
              ref.read(checkoutSessionProvider.notifier).reset();
              context.go('/home');
            },
          ),
        ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: tokens.inkPrimary,
          fontWeight: FontWeight.w700,
        );
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tabular ? style?.tabular : style,
            ),
          ),
        ],
      ),
    );
  }
}
