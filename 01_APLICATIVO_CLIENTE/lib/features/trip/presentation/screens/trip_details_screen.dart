import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/exports.dart';

final tripDetailsProvider =
    FutureProvider.autoDispose.family<TripDetails, String>((ref, tripId) async {
  final res = await ref.watch(bookingGatewayProvider).getTripDetails(tripId);
  return switch (res) {
    Success<TripDetails>(:final value) => value,
    FailureResult<TripDetails>(:final failure) => throw failure,
  };
});

/// Tela de detalhes completos da viagem: itinerário, duração, veículo, comodidades e política.
class TripDetailsScreen extends ConsumerWidget {
  const TripDetailsScreen({
    super.key,
    required this.tripId,
    required this.passengersCount,
  });

  final String tripId;
  final int passengersCount;

  static const Map<String, String> _cityImages = {
    'Rio de Janeiro': 'assets/images/banana-dest-rio.jpg',
    'Cabo Frio': 'assets/images/banana-dest-cabofrio.jpg',
    'Búzios': 'assets/images/banana-dest-buzios.jpg',
    'Rio das Ostras': 'assets/images/banana-dest-riodasostras.jpg',
    'Arraial do Cabo': 'assets/images/banana-dest-arraial.jpg',
    'São Paulo': 'assets/images/banana-dest-sp.jpg',
    'Campos dos Goytacazes': 'assets/images/banana-dest-campos.jpg',
    'Belo Horizonte': 'assets/images/banana-dest-bh.jpg',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final tripAsync = ref.watch(tripDetailsProvider(tripId));

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: tripAsync.when(
        loading: () => const Column(
          children: [
            AppPageHeader(showLogo: true),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: AppSkeletonCards(itemCount: 2),
              ),
            ),
          ],
        ),
        error: (_, _) => Column(
          children: [
            AppPageHeader(title: l10n.tripDetailsTitle),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppEmptyState(
                    icon: LucideIcons.bus,
                    title: l10n.tripNotFound,
                    subtitle: l10n.noTripsSubtitle,
                    actionLabel: l10n.backToHomeButton,
                    onAction: () => context.go('/home'),
                  ),
                ),
              ),
            ),
          ],
        ),
        data: (trip) {
          final bannerImg =
              _cityImages[trip.destinationCity] ?? 'assets/images/banana-bus-hero.jpg';
          final vehicleImg = switch (trip.vehicleType) {
            VehicleType.van => 'assets/images/banana-van.jpg',
            VehicleType.micro => 'assets/images/banana-micro.jpg',
            VehicleType.bus => 'assets/images/banana-bus-hero.jpg',
          };

          final routeBannerCard = Container(
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(tokens.cardRadius),
              border: Border.all(color: tokens.hairline),
              boxShadow: tokens.cardShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SizedBox(
                  height: 84,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(bannerImg, fit: BoxFit.cover),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xEB071320),
                              Color(0xB3071320),
                              Color(0xE6071320),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${trip.originCity} - ${trip.originState}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                LucideIcons.arrowRight,
                                size: 16,
                                color: Color(0xFF10243A),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '${trip.destinationCity} - ${trip.destinationState}',
                                textAlign: TextAlign.end,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          icon: LucideIcons.calendar,
                          iconColor: tokens.inkPrimary,
                          value: formatDateSp(trip.departsAt),
                          label: formatWeekdaySp(trip.departsAt),
                        ),
                      ),
                      Expanded(
                        child: _MetricTile(
                          icon: LucideIcons.clock,
                          iconColor: tokens.inkPrimary,
                          value: formatTimeSp(trip.departsAt),
                          label: l10n.departureLabel,
                        ),
                      ),
                      Expanded(
                        child: _MetricTile(
                          icon: LucideIcons.clock,
                          iconColor: tokens.accentText,
                          value: formatTimeSp(trip.arrivesAt),
                          label: l10n.estimatedArrivalLabel,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          final stopsAndDurationSection = LayoutBuilder(
            builder: (context, constraints) {
              final durationCard = Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tokens.surfaceMuted,
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  border: Border.all(color: tokens.hairline),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.clock,
                      size: 20,
                      color: tokens.inkPrimary,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatDurationMinutes(trip.durationMinutes),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800)
                          .tabular,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.tripDurationLabel,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              );

              final stopsCard = Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  border: Border.all(color: tokens.hairline),
                  boxShadow: tokens.cardShadow,
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < trip.stops.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == trip.stops.length - 1 ? 0 : 14,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              i == 0 ? LucideIcons.mapPin : LucideIcons.flag,
                              size: 16,
                              color: i == 0
                                  ? tokens.inkPrimary
                                  : tokens.accentText,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${trip.stops[i].city} - ${trip.stops[i].state}',
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    trip.stops[i].stopName,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );

              if (constraints.maxWidth < 310) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    stopsCard,
                    const SizedBox(height: 12),
                    durationCard,
                  ],
                );
              }

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: stopsCard),
                    const SizedBox(width: 12),
                    SizedBox(width: 108, child: durationCard),
                  ],
                ),
              );
            },
          );

          final vehicleCard = Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(tokens.cardRadius),
              border: Border.all(color: tokens.hairline),
              boxShadow: tokens.cardShadow,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 104,
                  height: 86,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      vehicleImg,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.categoryLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        trip.vehicleModel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      const Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        children: [
                          _AmenityBadge(
                            icon: LucideIcons.armchair,
                            label: 'Poltronas',
                          ),
                          _AmenityBadge(
                            icon: LucideIcons.wifi,
                            label: 'Wi-Fi',
                          ),
                          _AmenityBadge(
                            icon: LucideIcons.briefcase,
                            label: 'Bagageiro',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          final importantInfoCard = Container(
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
                    Icon(
                      LucideIcons.info,
                      size: 17,
                      color: tokens.inkPrimary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.importantInfoTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _InfoBlock(
                  icon: LucideIcons.shieldCheck,
                  title: l10n.cancellationInfoTitle,
                  text: trip.cancellationSummary,
                ),
                const SizedBox(height: 10),
                _InfoBlock(
                  icon: LucideIcons.briefcase,
                  title: l10n.baggageInfoTitle,
                  text: trip.baggageAllowance,
                ),
                const SizedBox(height: 10),
                _InfoBlock(
                  icon: LucideIcons.mapPin,
                  title: l10n.boardingInfoTitle,
                  text:
                      '${trip.stops.first.stopName}. ${trip.boardingInstructions}',
                ),
              ],
            ),
          );

          void goChooseSeats() {
            unawaited(
              context.push(
                '/trips/${trip.id}/seats?passengers=$passengersCount',
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 860;

              return Column(
                children: [
                  AppPageHeader(
                    showLogo: true,
                    rightAction: IconButton(
                      tooltip: l10n.shareTripLabel,
                      constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
                      icon: Icon(
                        LucideIcons.share2,
                        size: 20,
                        color: tokens.inkPrimary,
                      ),
                      onPressed: () {
                        unawaited(HapticFeedback.lightImpact());
                        unawaited(
                          SharePlus.instance.share(
                            ShareParams(
                              text:
                                  'Viagem RotaFlow: ${trip.originCity} → ${trip.destinationCity} '
                                  'em ${formatDateSp(trip.departsAt)} às ${formatTimeSp(trip.departsAt)}.',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (isDesktop)
                    Expanded(
                      child: CraftResponsiveWidth(
                        maxWidth: 1060,
                        child: Scrollbar(
                          child: SingleChildScrollView(
                            padding: edgeToEdgeListPadding(
                              context,
                              horizontal: 24,
                              top: 18,
                              extraBottom: 32,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.tripDetailsTitle,
                                  style:
                                      Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.tripDetailsSubtitle,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          routeBannerCard,
                                          const SizedBox(height: 14),
                                          stopsAndDurationSection,
                                          const SizedBox(height: 14),
                                          vehicleCard,
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    SizedBox(
                                      width: 344,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(18),
                                            decoration: BoxDecoration(
                                              color: tokens.surface,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                tokens.cardRadius,
                                              ),
                                              border: Border.all(
                                                color: tokens.hairline,
                                              ),
                                              boxShadow: tokens.cardShadow,
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  l10n.startingFromLabel,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  formatCentsBrl(
                                                    trip.basePriceCents,
                                                  ),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .headlineSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      )
                                                      .tabular,
                                                ),
                                                Text(
                                                  l10n.perPassengerLabel,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall,
                                                ),
                                                const SizedBox(height: 16),
                                                AppButton(
                                                  label:
                                                      l10n.chooseSeatsButton,
                                                  trailingIcon:
                                                      LucideIcons.arrowRight,
                                                  fullWidth: true,
                                                  onPressed: goChooseSeats,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          importantInfoCard,
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  else ...[
                    Expanded(
                      child: CraftResponsiveWidth(
                        maxWidth: 760,
                        child: Scrollbar(
                          child: ListView(
                            padding: edgeToEdgeListPadding(
                              context,
                              horizontal: 16,
                              top: 14,
                              extraBottom: 24,
                            ),
                            children: [
                              Text(
                                l10n.tripDetailsTitle,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.tripDetailsSubtitle,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 16),
                              routeBannerCard,
                              const SizedBox(height: 14),
                              stopsAndDurationSection,
                              const SizedBox(height: 14),
                              vehicleCard,
                              const SizedBox(height: 14),
                              importantInfoCard,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Sticky Footer CTA (mobile)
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
                            flex: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.startingFromLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    formatCentsBrl(trip.basePriceCents),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800)
                                        .tabular,
                                  ),
                                ),
                                Text(
                                  l10n.perPassengerLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 6,
                            child: AppButton(
                              label: l10n.chooseSeatsButton,
                              trailingIcon: LucideIcons.arrowRight,
                              compact: true,
                              fullWidth: true,
                              onPressed: goChooseSeats,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.tabular,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}

class _AmenityBadge extends StatelessWidget {
  const _AmenityBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: tokens.inkPrimary),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: tokens.inkPrimary,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 14, color: tokens.inkPrimary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 2),
              Text(text, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
