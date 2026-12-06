import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

final _seatMapBundleProvider = FutureProvider.autoDispose
    .family<({TripDetails trip, List<TripSeat> seats}), String>(
        (ref, tripId) async {
  final gateway = ref.watch(bookingGatewayProvider);
  final userId = ref.watch(authSessionProvider)?.id;
  final tripRes = await gateway.getTripDetails(tripId);
  final trip = switch (tripRes) {
    Success<TripDetails>(:final value) => value,
    FailureResult<TripDetails>(:final failure) => throw failure,
  };
  final seatsRes = await gateway.getSeatMap(tripId, userId);
  final seats = switch (seatsRes) {
    Success<List<TripSeat>>(:final value) => value,
    FailureResult<List<TripSeat>>(:final failure) => throw failure,
  };
  return (trip: trip, seats: seats);
});

/// Tela interativa de escolha de poltronas compatível com Van (15), Micro (28) e Ônibus (44).
class SeatMapScreen extends ConsumerStatefulWidget {
  const SeatMapScreen({
    super.key,
    required this.tripId,
    required this.passengersCount,
  });

  final String tripId;
  final int passengersCount;

  @override
  ConsumerState<SeatMapScreen> createState() => _SeatMapScreenState();
}

class _SeatMapScreenState extends ConsumerState<SeatMapScreen> {
  final Set<String> _selectedSeatIds = <String>{};
  bool _submittingHold = false;
  String? _errorMessage;

  void _toggleSeat(TripSeat seat, int maxSeats) {
    final isMine = seat.status == SeatStatus.available ||
        (seat.status == SeatStatus.held && seat.heldByCurrentUser);
    if (!isMine) return;

    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _errorMessage = null;
      if (_selectedSeatIds.contains(seat.id)) {
        _selectedSeatIds.remove(seat.id);
      } else if (_selectedSeatIds.length >= maxSeats) {
        if (maxSeats == 1) {
          _selectedSeatIds
            ..clear()
            ..add(seat.id);
        } else {
          final first = _selectedSeatIds.first;
          _selectedSeatIds
            ..remove(first)
            ..add(seat.id);
        }
      } else {
        _selectedSeatIds.add(seat.id);
      }
    });
  }

  Future<void> _confirmSeatsAndContinue(
    TripDetails trip,
    List<TripSeat> allSeats,
  ) async {
    final selectedSeats = allSeats
        .where((s) => _selectedSeatIds.contains(s.id))
        .toList()
      ..sort((a, b) => a.label.compareTo(b.label));

    if (selectedSeats.isEmpty || _submittingHold) return;

    final user = ref.read(authSessionProvider) ??
        ref.read(bookingGatewayProvider).defaultUser;

    setState(() {
      _submittingHold = true;
      _errorMessage = null;
    });

    final result = await ref.read(bookingGatewayProvider).holdSeats(
          tripId: trip.id,
          seatIds: selectedSeats.map((s) => s.id).toList(),
          userId: user.id,
        );

    if (!mounted) return;
    setState(() => _submittingHold = false);

    switch (result) {
      case Success<({List<String> holdIds, DateTime expiresAt})>(:final value):
        unawaited(HapticFeedback.mediumImpact());
        ref.read(checkoutSessionProvider.notifier).startFromSeatHold(
              trip: trip,
              selectedSeats: selectedSeats,
              holdIds: value.holdIds,
              expiresAt: value.expiresAt,
              desiredCount: widget.passengersCount,
              buyer: ref.read(authSessionProvider),
            );
        unawaited(context.push('/checkout/passengers'));
      case FailureResult<({List<String> holdIds, DateTime expiresAt})>(
          :final failure
        ):
        unawaited(HapticFeedback.heavyImpact());
        setState(() => _errorMessage = failure.message);
        ref.invalidate(_seatMapBundleProvider(widget.tripId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final bundleAsync = ref.watch(_seatMapBundleProvider(widget.tripId));
    final desired = widget.passengersCount.clamp(1, 6);

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: bundleAsync.when(
        loading: () => Column(
          children: [
            AppPageHeader(
              title: l10n.seatMapTitle,
              subtitle: l10n.seatMapSubtitle,
            ),
            const CheckoutStepper(currentStep: 1),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: AppSkeletonCards(itemCount: 2),
              ),
            ),
          ],
        ),
        error: (_, _) => Column(
          children: [
            AppPageHeader(title: l10n.seatMapTitle),
            Expanded(
              child: AppErrorView(
                message: l10n.tripNotFound,
                onRetry: () => ref.invalidate(_seatMapBundleProvider(widget.tripId)),
              ),
            ),
          ],
        ),
        data: (bundle) {
          final trip = bundle.trip;
          final seats = bundle.seats;
          final rowsMap = <int, List<TripSeat>>{};
          for (final seat in seats) {
            rowsMap.putIfAbsent(seat.row, () => <TripSeat>[]).add(seat);
          }
          final sortedRowNumbers = rowsMap.keys.toList()..sort();
          final selectedCount = _selectedSeatIds.length;
          final totalCents = trip.basePriceCents * selectedCount;
          final canProceed = selectedCount == desired && !_submittingHold;

          return Column(
            children: [
              AppPageHeader(
                title: l10n.seatMapTitle,
                subtitle:
                    '${trip.originCity} → ${trip.destinationCity} • ${formatTimeSp(trip.departsAt)}',
              ),
              const CheckoutStepper(currentStep: 1),
              Expanded(
                child: CraftResponsiveWidth(
                  maxWidth: 640,
                  child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  children: [
                    // Aviso amigável sobre reserva temporária de 10 minutos
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(tokens.cardRadius),
                        border: Border.all(
                          color: tokens.hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.clock,
                            size: 18,
                            color: tokens.inkPrimary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.seatHoldNotice,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: tokens.inkPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Legenda multi-sinal (cor + ícone + texto)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(tokens.cardRadius),
                        border: Border.all(color: tokens.hairline),
                      ),
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _LegendChip(
                            label: l10n.seatAvailable,
                            fill: tokens.surface,
                            border: tokens.controlBorder,
                          ),
                          _LegendChip(
                            label: l10n.seatSelected,
                            fill: tokens.isDark
                                ? tokens.accentCta
                                : tokens.brandPrimary,
                            border: tokens.isDark
                                ? tokens.accentCta
                                : tokens.brandPrimary,
                            icon: LucideIcons.check,
                            iconColor: tokens.isDark
                                ? tokens.onAccentCta
                                : tokens.onBrandPrimary,
                          ),
                          _LegendChip(
                            label: l10n.seatTaken,
                            fill: tokens.surfaceMuted,
                            border: tokens.hairline,
                            icon: LucideIcons.x,
                            iconColor: tokens.inkMuted,
                          ),
                          _LegendChip(
                            label: l10n.seatBlocked,
                            fill: tokens.surfaceMuted,
                            border: tokens.hairline,
                            icon: LucideIcons.ban,
                            iconColor: tokens.inkMuted,
                          ),
                          _LegendChip(
                            label: l10n.seatAccessible,
                            fill: tokens.accent.withValues(
                              alpha: tokens.isDark ? 0.18 : 0.14,
                            ),
                            border: tokens.accentText,
                            icon: LucideIcons.accessibility,
                            iconColor: tokens.accentText,
                          ),
                        ],
                      ),
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        container: true,
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: tokens.dangerSurface,
                            borderRadius:
                                BorderRadius.circular(tokens.controlRadius),
                            border: Border.all(
                              color: tokens.danger.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.circleAlert,
                                size: 18,
                                color: tokens.danger,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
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
                      ),
                    ],

                    const SizedBox(height: 14),

                    // Carroceria do veículo com cabine + matriz de poltronas
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 18),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: tokens.hairline, width: 1.4),
                        boxShadow: tokens.cardShadow,
                      ),
                      child: Column(
                        children: [
                          // Cabine do motorista e frente
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: tokens.hairline),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.circleDot,
                                  size: 18,
                                  color: tokens.inkPrimary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.driverCabinLabel,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: tokens.inkPrimary,
                                        letterSpacing: 0.7,
                                      ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      '${trip.categoryLabel} • ${l10n.frontLabel}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Matriz de fileiras
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final isVan = trip.vehicleType == VehicleType.van;
                              final maxSeatsPerRow = isVan ? 3 : 4;
                              const aisleGap = 16.0;
                              const cellGap = 8.0;
                              final availableWidth = constraints.maxWidth;
                              final computedWidth = ((availableWidth -
                                          aisleGap -
                                          (maxSeatsPerRow - 1) * cellGap) /
                                      maxSeatsPerRow)
                                  .floorToDouble();
                              final seatWidth =
                                  math.max(48.0, math.min(62.0, computedWidth));

                              return Column(
                                children: [
                                  for (final rowNum in sortedRowNumbers) ...[
                                    _buildSeatRow(
                                      rowSeats: rowsMap[rowNum]!
                                        ..sort((a, b) => a.col.compareTo(b.col)),
                                      seatWidth: seatWidth,
                                      aisleGap: aisleGap,
                                      isVan: isVan,
                                      desiredCount: desired,
                                    ),
                                    if (rowNum != sortedRowNumbers.last)
                                      const SizedBox(height: 10),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                  ),
                ),
              ),

              // Rodapé fixo com resumo da seleção e CTA
              Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  MediaQuery.viewPaddingOf(context).bottom + 12,
                ),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  border: Border(top: BorderSide(color: tokens.hairline)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            selectedCount == 0
                                ? (desired == 1
                                    ? l10n.seatSingular
                                    : l10n.seatPlural(desired))
                                : '${selectedCount == 1 ? l10n.seatSingular : l10n.seatPlural(selectedCount)} / ${l10n.seatPlural(desired)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatCentsBrl(
                              selectedCount == 0
                                  ? trip.basePriceCents
                                  : totalCents,
                            ),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800)
                                .tabular,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 6,
                      child: AppButton(
                        label: l10n.continueButton,
                        trailingIcon: LucideIcons.arrowRight,
                        fullWidth: true,
                        isLoading: _submittingHold,
                        onPressed: canProceed
                            ? () => _confirmSeatsAndContinue(trip, seats)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSeatRow({
    required List<TripSeat> rowSeats,
    required double seatWidth,
    required double aisleGap,
    required bool isVan,
    required int desiredCount,
  }) {
    final leftSeats = rowSeats.where((s) => s.col < 2).toList();
    final rightSeats = rowSeats.where((s) => s.col > 2).toList();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < leftSeats.length; i++) ...[
          _SeatTile(
            key: ValueKey('seat_${leftSeats[i].id}'),
            seat: leftSeats[i],
            selected: _selectedSeatIds.contains(leftSeats[i].id),
            width: seatWidth,
            onTap: () => _toggleSeat(leftSeats[i], desiredCount),
          ),
          if (i < leftSeats.length - 1) const SizedBox(width: 8),
        ],
        SizedBox(width: aisleGap),
        if (isVan && rightSeats.length == 1) ...[
          _SeatTile(
            key: ValueKey('seat_${rightSeats.first.id}'),
            seat: rightSeats.first,
            selected: _selectedSeatIds.contains(rightSeats.first.id),
            width: seatWidth,
            onTap: () => _toggleSeat(rightSeats.first, desiredCount),
          ),
        ] else ...[
          for (var i = 0; i < rightSeats.length; i++) ...[
            _SeatTile(
              key: ValueKey('seat_${rightSeats[i].id}'),
              seat: rightSeats[i],
              selected: _selectedSeatIds.contains(rightSeats[i].id),
              width: seatWidth,
              onTap: () => _toggleSeat(rightSeats[i], desiredCount),
            ),
            if (i < rightSeats.length - 1) const SizedBox(width: 8),
          ],
        ],
      ],
    );
  }
}

class _SeatTile extends StatefulWidget {
  const _SeatTile({
    super.key,
    required this.seat,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final TripSeat seat;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  State<_SeatTile> createState() => _SeatTileState();
}

class _SeatTileState extends State<_SeatTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final seat = widget.seat;
    final selected = widget.selected;
    final isBlocked = seat.isBlocked || seat.status == SeatStatus.blocked;
    final isSold = seat.status == SeatStatus.sold ||
        (seat.status == SeatStatus.held && !seat.heldByCurrentUser);
    final isInteractive = !isBlocked && !isSold;

    final Color bg;
    final Color fg;
    final Color borderColor;
    final String statusText;

    if (selected) {
      bg = tokens.isDark ? tokens.accentCta : tokens.brandPrimary;
      fg = tokens.isDark ? tokens.onAccentCta : tokens.onBrandPrimary;
      borderColor = bg;
      statusText = l10n.seatSelected;
    } else if (isBlocked) {
      bg = tokens.surfaceMuted;
      fg = tokens.inkMuted;
      borderColor = tokens.hairline;
      statusText = l10n.seatBlocked;
    } else if (isSold) {
      bg = tokens.surfaceMuted;
      fg = tokens.inkMuted;
      borderColor = tokens.hairline;
      statusText = l10n.seatTaken;
    } else if (seat.isAccessible) {
      bg = tokens.accent.withValues(alpha: tokens.isDark ? 0.18 : 0.14);
      fg = tokens.accentText;
      borderColor = tokens.accentText;
      statusText = '${l10n.seatAvailable}, ${l10n.seatAccessible}';
    } else {
      bg = tokens.surface;
      fg = tokens.inkPrimary;
      borderColor = tokens.controlBorder;
      statusText = l10n.seatAvailable;
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: isInteractive,
      excludeSemantics: true,
      label: 'Poltrona ${seat.label}, $statusText',
      child: FocusableActionDetector(
        enabled: isInteractive,
        mouseCursor:
            isInteractive ? SystemMouseCursors.click : SystemMouseCursors.basic,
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
              if (isInteractive) widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isInteractive ? widget.onTap : null,
          child: SizedBox(
            width: widget.width,
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMotion.micro,
              curve: AppMotion.easeOutStrong,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _focused ? tokens.accent : borderColor,
                width: _focused ? 2.4 : (selected || seat.isAccessible ? 1.8 : 1.2),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isBlocked)
                    Icon(LucideIcons.ban, size: 15, color: fg)
                  else if (isSold)
                    Icon(LucideIcons.x, size: 15, color: fg)
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          seat.label,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: fg,
                                fontWeight: FontWeight.w800,
                              )
                              .tabular,
                        ),
                        if (selected) ...[
                          const SizedBox(width: 2),
                          Icon(LucideIcons.check, size: 12, color: fg),
                        ] else if (seat.isAccessible) ...[
                          const SizedBox(width: 2),
                          Icon(LucideIcons.accessibility, size: 12, color: fg),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.label,
    required this.fill,
    required this.border,
    this.icon,
    this.iconColor,
  });

  final String label;
  final Color fill;
  final Color border;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: border, width: 1.4),
          ),
          alignment: Alignment.center,
          child: icon != null
              ? Icon(icon, size: 11, color: iconColor)
              : null,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
