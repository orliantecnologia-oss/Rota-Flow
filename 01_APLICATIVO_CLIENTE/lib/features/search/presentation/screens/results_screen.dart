import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';
import '../../../../l10n/app_localizations.dart';
import '../controllers/search_controller.dart';
import '../widgets/trip_card.dart';

enum _TripSortMode { time, price, duration }

/// Tela de resultados de busca com ordenação, filtros de veículo e State Triad.
class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({
    super.key,
    required this.originCity,
    required this.destinationCity,
    required this.travelDateKey,
    required this.passengersCount,
  });

  final String originCity;
  final String destinationCity;
  final String travelDateKey;
  final int passengersCount;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  _TripSortMode _sortMode = _TripSortMode.time;
  VehicleType? _vehicleFilter;

  String get _formattedDate {
    final p = widget.travelDateKey.split('-');
    if (p.length != 3) return widget.travelDateKey;
    return '${p[2]}/${p[1]}/${p[0]}';
  }

  List<TripSummary> _applyFilters(List<TripSummary> source) {
    final filtered = _vehicleFilter == null
        ? List<TripSummary>.from(source)
        : source.where((t) => t.vehicleType == _vehicleFilter).toList();

    filtered.sort((a, b) {
      return switch (_sortMode) {
        _TripSortMode.price => a.basePriceCents.compareTo(b.basePriceCents),
        _TripSortMode.duration => a.durationMinutes.compareTo(b.durationMinutes),
        _TripSortMode.time => a.departsAt.compareTo(b.departsAt),
      };
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final query = SearchQueryState(
      originCity: widget.originCity,
      destinationCity: widget.destinationCity,
      travelDateKey: widget.travelDateKey,
      passengersCount: widget.passengersCount,
    );

    final tripsAsync = ref.watch(tripSearchResultsProvider(query));

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: Column(
        children: [
          AppPageHeader(
            showLogo: true,
            onBack: () => context.go('/home'),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 860;
                if (isDesktop) {
                  return CraftResponsiveWidth(
                    maxWidth: 1120,
                    child: Scrollbar(
                      child: SingleChildScrollView(
                        padding: edgeToEdgeListPadding(
                          context,
                          horizontal: 24,
                          top: 18,
                          extraBottom: 32,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 312,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildSearchSummaryCard(
                                    context,
                                    tokens,
                                    l10n,
                                  ),
                                  const SizedBox(height: 14),
                                  _buildFilterSidebarPanel(
                                    context,
                                    tokens,
                                    l10n,
                                  ),
                                  const SizedBox(height: 14),
                                  _buildTrustBarCard(context, tokens, l10n),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.resultsTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                  const SizedBox(height: 4),
                                  tripsAsync.when(
                                    data: (raw) {
                                      final list = _applyFilters(raw);
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Text(
                                            list.isNotEmpty
                                                ? l10n.resultsFoundSubtitle
                                                : l10n.resultsEmptySubtitle,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                          const SizedBox(height: 16),
                                          _buildTripsList(list, l10n),
                                        ],
                                      );
                                    },
                                    loading: () => const Padding(
                                      padding: EdgeInsets.only(top: 12),
                                      child: AppSkeletonCards(itemCount: 3),
                                    ),
                                    error: (err, _) => Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: AppErrorView(
                                        message: l10n.errorLoadingTrips,
                                        onRetry: () => ref.invalidate(
                                          tripSearchResultsProvider(query),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return CraftResponsiveWidth(
                  maxWidth: 840,
                  child: Scrollbar(
                    child: ListView(
                      padding: edgeToEdgeListPadding(
                        context,
                        horizontal: 16,
                        top: 12,
                        extraBottom: 32,
                      ),
                      children: [
                        _buildSearchSummaryCard(context, tokens, l10n),
                        const SizedBox(height: 16),
                        Text(
                          l10n.resultsTitle,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        tripsAsync.when(
                          data: (raw) {
                            final list = _applyFilters(raw);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  list.isNotEmpty
                                      ? l10n.resultsFoundSubtitle
                                      : l10n.resultsEmptySubtitle,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 12),
                                HorizontalEdgeFade(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: _buildSortPills(
                                        l10n,
                                        trailingGap: 8,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                HorizontalEdgeFade(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: _buildVehiclePills(
                                        l10n,
                                        trailingGap: 8,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _buildTripsList(list, l10n),
                                _buildTrustBarCard(context, tokens, l10n),
                              ],
                            );
                          },
                          loading: () => const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: AppSkeletonCards(itemCount: 3),
                          ),
                          error: (err, _) => Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: AppErrorView(
                              message: l10n.errorLoadingTrips,
                              onRetry: () => ref.invalidate(
                                tripSearchResultsProvider(query),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSummaryCard(
    BuildContext context,
    AppBrandTokens tokens,
    AppLocalizations l10n,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: tokens.hairline),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.originCity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  LucideIcons.arrowLeftRight,
                  size: 15,
                  color: tokens.inkMuted,
                ),
              ),
              Expanded(
                child: Text(
                  widget.destinationCity,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.calendar,
                          size: 13,
                          color: tokens.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formattedDate,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.tabular,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.users,
                          size: 13,
                          color: tokens.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.passengersCount == 1
                              ? l10n.passengerSingular
                              : l10n.passengerPlural(widget.passengersCount),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.tabular,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => context.go('/home'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: tokens.accentText,
                ),
                icon: const Icon(LucideIcons.pencil, size: 14),
                label: Text(l10n.editSearchButton),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSidebarPanel(
    BuildContext context,
    AppBrandTokens tokens,
    AppLocalizations l10n,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: tokens.hairline),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _buildSortPills(l10n),
          ),
          const Divider(height: 22),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _buildVehiclePills(l10n),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSortPills(
    AppLocalizations l10n, {
    double trailingGap = 0,
  }) {
    return [
      for (final item in [
        (mode: _TripSortMode.time, label: l10n.sortEarliest),
        (mode: _TripSortMode.price, label: l10n.sortLowestPrice),
        (mode: _TripSortMode.duration, label: l10n.sortFastest),
      ])
        Padding(
          padding: EdgeInsets.only(right: trailingGap),
          child: _FilterPill(
            label: item.label,
            selected: _sortMode == item.mode,
            usePrimaryStyle: true,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              setState(() => _sortMode = item.mode);
            },
          ),
        ),
    ];
  }

  List<Widget> _buildVehiclePills(
    AppLocalizations l10n, {
    double trailingGap = 0,
  }) {
    return [
      for (final item in [
        (type: null as VehicleType?, label: l10n.filterAllVehicles),
        (type: VehicleType.van, label: l10n.filterVan),
        (type: VehicleType.bus, label: l10n.filterBus),
        (type: VehicleType.micro, label: l10n.filterMicro),
      ])
        Padding(
          padding: EdgeInsets.only(right: trailingGap),
          child: _FilterPill(
            label: item.label,
            selected: _vehicleFilter == item.type,
            usePrimaryStyle: false,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              setState(() => _vehicleFilter = item.type);
            },
          ),
        ),
    ];
  }

  Widget _buildTripsList(List<TripSummary> list, AppLocalizations l10n) {
    if (list.isEmpty) {
      return AppEmptyState(
        icon: LucideIcons.bus,
        title: l10n.noTripsTitle,
        subtitle: l10n.noTripsSubtitle,
        actionLabel: l10n.showAllVehiclesButton,
        onAction: () => setState(() => _vehicleFilter = null),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < list.length; i++) ...[
          CraftStaggeredItem(
            key: ValueKey('stagger_${list[i].id}'),
            index: i,
            child: TripResultCard(
              key: ValueKey(list[i].id),
              trip: list[i],
              onSelect: () {
                unawaited(HapticFeedback.lightImpact());
                unawaited(
                  context.push(
                    '/trips/${list[i].id}?passengers=${widget.passengersCount}',
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildTrustBarCard(
    BuildContext context,
    AppBrandTokens tokens,
    AppLocalizations l10n,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: tokens.hairline),
      ),
      child: Row(
        children: [
          Icon(
            LucideIcons.shieldCheck,
            size: 24,
            color: tokens.success,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.trustBarTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.trustBarSubtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatefulWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.usePrimaryStyle,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool usePrimaryStyle;
  final VoidCallback onTap;

  @override
  State<_FilterPill> createState() => _FilterPillState();
}

class _FilterPillState extends State<_FilterPill> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color bg;
    final Color fg;
    final Color border;

    if (widget.selected) {
      bg = widget.usePrimaryStyle ? tokens.brandPrimary : tokens.accentCta;
      fg = widget.usePrimaryStyle ? tokens.onBrandPrimary : tokens.onAccentCta;
      border = bg;
    } else {
      bg = _hovered ? tokens.surfaceMuted : tokens.surface;
      fg = tokens.inkPrimary;
      border = _focused ? tokens.accentCta : tokens.hairline;
    }

    return Semantics(
      button: true,
      selected: widget.selected,
      excludeSemantics: true,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (focused) {
          if (_focused != focused) setState(() => _focused = focused);
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (_) {
            if (!_hovered) setState(() => _hovered = true);
          },
          onExit: (_) {
            if (_hovered) setState(() => _hovered = false);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) {
              if (!_pressed) setState(() => _pressed = true);
            },
            onTapUp: (_) {
              if (_pressed) setState(() => _pressed = false);
            },
            onTapCancel: () {
              if (_pressed) setState(() => _pressed = false);
            },
            onTap: widget.onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: AnimatedScale(
                  scale: (!reduceMotion && _pressed) ? 0.96 : 1.0,
                  duration: reduceMotion ? Duration.zero : AppMotion.press,
                  curve: AppMotion.easeOutStrong,
                  child: AnimatedContainer(
                    duration: reduceMotion ? Duration.zero : AppMotion.micro,
                    curve: AppMotion.easeOutStrong,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(tokens.pillRadius),
                      border: Border.all(
                        color: border,
                        width: _focused ? 2.0 : 1.0,
                      ),
                    ),
                    child: Text(
                      widget.label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
