import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

enum _TripsTab { upcoming, completed, cancelled }

/// Tela de gerenciamento das passagens do usuário organizadas por Próximas, Concluídas e Canceladas.
class MyTripsScreen extends ConsumerStatefulWidget {
  const MyTripsScreen({super.key});

  @override
  ConsumerState<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends ConsumerState<MyTripsScreen> {
  final ScrollController _scrollController = ScrollController();
  _TripsTab _selectedTab = _TripsTab.upcoming;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final ticketsAsync = ref.watch(myTicketsProvider);
    final bottomSpace = MediaQuery.viewPaddingOf(context).bottom + 104;

    ref.listen<int>(shellScrollToTopTickProvider, (_, _) {
      if (_scrollController.hasClients) {
        final reduceMotion = MediaQuery.disableAnimationsOf(context);
        if (reduceMotion) {
          _scrollController.jumpTo(0);
        } else {
          unawaited(
            _scrollController.animateTo(
              0,
              duration: AppMotion.enter,
              curve: AppMotion.easeOutStrong,
            ),
          );
        }
      }
    });

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabeçalho padronizado para telas de abas
          Container(
            padding: EdgeInsets.fromLTRB(
              12,
              MediaQuery.viewPaddingOf(context).top + 8,
              12,
              12,
            ),
            decoration: BoxDecoration(
              color: tokens.surface,
              border: Border(bottom: BorderSide(color: tokens.hairline)),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.drawerOpenMenuLabel,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(
                    LucideIcons.menu,
                    size: 22,
                    color: tokens.inkPrimary,
                  ),
                  onPressed: () {
                    unawaited(HapticFeedback.lightImpact());
                    Scaffold.maybeOf(context)?.openDrawer();
                  },
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.myTripsTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        l10n.myTripsSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.accountButtonLabel,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      unawaited(HapticFeedback.lightImpact());
                      context.go('/profile');
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      child: const Center(child: UserAvatarWidget(size: 36)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Seletor segmentado das 3 abas
          Container(
            color: tokens.surface,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: CraftResponsiveWidth(
              maxWidth: 840,
              child: Row(
                children: [
                  for (final tab in _TripsTab.values) ...[
                    Expanded(
                      child: _TabPill(
                        label: switch (tab) {
                          _TripsTab.upcoming => l10n.tabUpcoming,
                          _TripsTab.completed => l10n.tabCompleted,
                          _TripsTab.cancelled => l10n.tabCancelled,
                        },
                        selected: _selectedTab == tab,
                        onTap: () {
                          unawaited(HapticFeedback.selectionClick());
                          setState(() => _selectedTab = tab);
                        },
                      ),
                    ),
                    if (tab != _TripsTab.values.last) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),

          Expanded(
            child: CraftResponsiveWidth(
              maxWidth: 840,
              child: ticketsAsync.when(
              loading: () => Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, bottomSpace),
                child: const AppSkeletonCards(itemCount: 3),
              ),
              error: (_, _) => AppErrorView(
                message: l10n.errorLoadingTrips,
                onRetry: () => ref.read(myTicketsProvider.notifier).refresh(),
              ),
              data: (tickets) {
                final now = DateTime.now().toUtc();
                final filtered = tickets.where((t) {
                  return switch (_selectedTab) {
                    _TripsTab.upcoming =>
                      t.status == TicketStatus.valid && t.departsAt.isAfter(now),
                    _TripsTab.completed => t.status == TicketStatus.used ||
                        (t.status == TicketStatus.valid &&
                            !t.departsAt.isAfter(now)),
                    _TripsTab.cancelled => t.status == TicketStatus.cancelled,
                  };
                }).toList();

                if (filtered.isEmpty) {
                  return ListView(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(20, 32, 20, bottomSpace),
                    children: [
                      AppEmptyState(
                        icon: LucideIcons.ticket,
                        title: l10n.noTripsInTabTitle,
                        subtitle: l10n.noTripsInTabSubtitle,
                        actionLabel: l10n.drawerSearchTickets,
                        onAction: () => context.go('/home'),
                      ),
                    ],
                  );
                }

                return RefreshIndicator(
                  color: tokens.accentCta,
                  onRefresh: () =>
                      ref.read(myTicketsProvider.notifier).refresh(),
                  child: ListView.separated(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(16, 14, 16, bottomSpace),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final ticket = filtered[index];
                      return CraftStaggeredItem(
                        key: ValueKey('my_ticket_${ticket.id}'),
                        index: index,
                        child: _TicketSummaryCard(
                          ticket: ticket,
                          onOpen: () =>
                              unawaited(context.push('/tickets/${ticket.id}')),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : AppMotion.micro,
              curve: AppMotion.easeOutStrong,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? tokens.brandPrimary : tokens.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? tokens.brandPrimary : tokens.hairline,
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: selected ? tokens.onBrandPrimary : tokens.inkPrimary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketSummaryCard extends StatelessWidget {
  const _TicketSummaryCard({
    required this.ticket,
    required this.onOpen,
  });

  final TicketRecord ticket;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final now = DateTime.now().toUtc();

    final String statusLabel;
    final Color statusBg;
    final Color statusFg;
    final IconData statusIcon;

    if (ticket.status == TicketStatus.cancelled) {
      statusLabel = l10n.statusCancelled;
      statusBg = tokens.dangerSurface;
      statusFg = tokens.danger;
      statusIcon = LucideIcons.circleX;
    } else if (ticket.status == TicketStatus.used ||
        !ticket.departsAt.isAfter(now)) {
      statusLabel = l10n.statusUsed;
      statusBg = tokens.surfaceMuted;
      statusFg = tokens.inkMuted;
      statusIcon = LucideIcons.check;
    } else {
      statusLabel = l10n.statusConfirmed;
      statusBg = tokens.successSurface;
      statusFg = tokens.success;
      statusIcon = LucideIcons.circleCheck;
    }

    return AppPressable(
      onTap: onOpen,
      pressScale: 0.985,
      hoverBorderRadius: tokens.cardRadius,
      hoverBorderColor: tokens.accentCta.withValues(alpha: 0.45),
      semanticLabel:
          '$statusLabel ${ticket.code}: ${ticket.originCity} para ${ticket.destinationCity}, '
          '${formatDateSp(ticket.departsAt)} às ${formatTimeSp(ticket.departsAt)}, '
          '${l10n.seatLabelShort(ticket.seatLabel)}. ${l10n.seeTicketButton}',
      child: Container(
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
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 13, color: statusFg),
                      const SizedBox(width: 5),
                      Text(
                        statusLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: statusFg,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  ticket.code,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: tokens.inkMuted)
                      .tabular,
                ),
              ],
            ),
            const SizedBox(height: 12),

            Text(
              '${ticket.originCity} → ${ticket.destinationCity}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${formatDateSp(ticket.departsAt)} • '
              '${formatTimeSp(ticket.departsAt)} • ${ticket.categoryLabel}',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: tokens.inkMuted)
                  .tabular,
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.passengerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: tokens.inkPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.seatLabelShort(ticket.seatLabel),
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              color: tokens.accentText,
                              fontWeight: FontWeight.w700,
                            )
                            .tabular,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                IgnorePointer(
                  child: AppButton(
                    label: l10n.seeTicketButton,
                    compact: true,
                    variant: AppButtonVariant.secondary,
                    trailingIcon: LucideIcons.qrCode,
                    onPressed: onOpen,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
