import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/booking_models.dart';
import '../theme/app_motion.dart';
import '../theme/app_tokens.dart';
import '../utils/display_extensions.dart';
import '../utils/money_formatter.dart';
import 'app_pressable.dart';
import 'edge_to_edge_helpers.dart';

/// Carrossel horizontal contínuo de destinos populares com `HorizontalEdgeFade`.
class ContinuousDestinationSlider extends StatefulWidget {
  const ContinuousDestinationSlider({
    super.key,
    required this.destinations,
    required this.onSelect,
  });

  final List<PopularDestination> destinations;
  final ValueChanged<PopularDestination> onSelect;

  @override
  State<ContinuousDestinationSlider> createState() =>
      _ContinuousDestinationSliderState();
}

class _ContinuousDestinationSliderState
    extends State<ContinuousDestinationSlider> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_controller.hasClients) return;
    HapticFeedback.selectionClick();
    final target = (_controller.offset + delta)
        .clamp(0.0, _controller.position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(target);
    } else {
      _controller.animateTo(
        target,
        duration: AppMotion.enter,
        curve: AppMotion.easeOutStrong,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cardHeight = textScale > 1.15 ? 148.0 : 132.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Destinos populares',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _scrollBy(-220),
                    tooltip: 'Rolar destinos para a esquerda',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(
                      LucideIcons.chevronLeft,
                      size: 18,
                      color: tokens.inkPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _scrollBy(220),
                    tooltip: 'Rolar destinos para a direita',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: tokens.inkPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: cardHeight,
          child: HorizontalEdgeFade(
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.destinations.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final dest = widget.destinations[index];
                return _DestinationCard(
                  destination: dest,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    widget.onSelect(dest);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.destination,
    required this.onTap,
  });

  final PopularDestination destination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final priceLabel =
        'A partir de ${formatCentsBrl(destination.startingPriceCents)}';

    return AppPressable(
      onTap: onTap,
      semanticLabel: '${destination.city}, ${destination.state}. $priceLabel',
      child: SizedBox(
        width: 164,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  destination.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: Color(0xFF173D59),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Color(0xF2071320),
                        Color(0xAD071320),
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        destination.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.mapPin,
                            size: 11,
                            color: Color(0xFFF28C38),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${destination.state} • $priceLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: const Color(0xFFF1F5F9),
                                    fontSize: 10.5,
                                  )
                                  .tabular,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: tokens.isDark
                            ? const Color(0x22FFFFFF)
                            : const Color(0x180F172A),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}
