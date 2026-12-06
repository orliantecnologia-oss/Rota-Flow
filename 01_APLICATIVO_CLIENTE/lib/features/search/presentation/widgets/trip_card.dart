import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

/// Card de opção de viagem com foto do veículo, linha do tempo partida→chegada e CTA.
class TripResultCard extends StatelessWidget {
  const TripResultCard({
    super.key,
    required this.trip,
    required this.onSelect,
  });

  final TripSummary trip;
  final VoidCallback onSelect;

  String get _vehicleAsset {
    return switch (trip.vehicleType) {
      VehicleType.van => 'assets/images/banana-van.jpg',
      VehicleType.micro => 'assets/images/banana-micro.jpg',
      VehicleType.bus => 'assets/images/banana-bus-hero.jpg',
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final cardBg = trip.isBestOption
        ? Color.alphaBlend(
            tokens.accent.withValues(alpha: tokens.isDark ? 0.08 : 0.04),
            tokens.surface,
          )
        : tokens.surface;

    return AppPressable(
      onTap: onSelect,
      pressScale: 0.985,
      hoverBorderRadius: tokens.cardRadius,
      hoverBorderColor: tokens.accentCta.withValues(alpha: 0.45),
      semanticLabel:
          '${trip.categoryLabel}, ${formatTimeSp(trip.departsAt)} ${trip.originCity} para ${formatTimeSp(trip.arrivesAt)} ${trip.destinationCity}, ${formatCentsBrl(trip.basePriceCents)}, ${l10n.availableSeatsCount(trip.availableSeatsCount)}, ${l10n.selectButton}',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          border: Border.all(
            color: trip.isBestOption ? tokens.accentCta : tokens.hairline,
            width: trip.isBestOption ? 1.8 : 1.0,
          ),
          boxShadow: tokens.cardShadow,
        ),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
          // Linha 1: Categoria / Melhor opção + Preço
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (trip.isBestOption)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.accentCta,
                          borderRadius:
                              BorderRadius.circular(tokens.pillRadius),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.star,
                              size: 12,
                              color: tokens.onAccentCta,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                l10n.bestOptionBadge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: tokens.onAccentCta,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surfaceMuted,
                        borderRadius: BorderRadius.circular(tokens.pillRadius),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.bus,
                            size: 12,
                            color: tokens.inkPrimary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              trip.categoryLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: tokens.inkPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatCentsBrl(trip.basePriceCents),
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)
                        .tabular,
                  ),
                  Text(
                    l10n.perPassengerLabel,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Linha 2: Miniatura do veículo + Timeline Partida → Duração → Chegada
          Row(
            children: [
              SizedBox(
                width: 68,
                height: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    _vehicleAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: tokens.surfaceMuted,
                      child: Icon(LucideIcons.bus, color: tokens.inkMuted),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              formatTimeSp(trip.departsAt),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800)
                                  .tabular,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            trip.originCity,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.clock,
                                    size: 11,
                                    color: tokens.inkMuted,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    formatDurationMinutes(trip.durationMinutes),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.tabular,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: 46,
                                height: 8,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      height: 2,
                                      color: tokens.hairline,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: tokens.controlBorder,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: tokens.accentCta,
                                          shape: BoxShape.circle,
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
                    ),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              formatTimeSp(trip.arrivesAt),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800)
                                  .tabular,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            trip.destinationCity,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(color: tokens.hairline),
          const SizedBox(height: 10),

          // Linha 3: Assentos disponíveis + CTA
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.armchair,
                          size: 14,
                          color: tokens.accentText,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            l10n.availableSeatsCount(trip.availableSeatsCount),
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: tokens.inkPrimary,
                                  fontWeight: FontWeight.w700,
                                )
                                .tabular,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      trip.vehicleModel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              IgnorePointer(
                child: AppButton(
                  label: l10n.selectButton,
                  trailingIcon: LucideIcons.arrowRight,
                  compact: true,
                  onPressed: onSelect,
                ),
              ),
            ],
          ),
        ],
          ),
        ),
      ),
    );
  }
}
