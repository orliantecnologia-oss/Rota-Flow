import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/booking_models.dart';
import '../theme/app_motion.dart';
import '../theme/app_tokens.dart';

/// Banner Hero configurável com rotação automática a cada 5s, pausa ao arrastar
/// e adaptação segura para `TextScaler` até 1.35x sem reticências nos títulos.
class PromoHeroCarousel extends StatefulWidget {
  const PromoHeroCarousel({
    super.key,
    required this.banners,
    required this.onBannerTap,
  });

  final List<PromoBanner> banners;
  final ValueChanged<PromoBanner> onBannerTap;

  @override
  State<PromoHeroCarousel> createState() => _PromoHeroCarouselState();
}

class _PromoHeroCarouselState extends State<PromoHeroCarousel> {
  late final PageController _pageController;
  Timer? _autoTimer;
  int _activeIndex = 0;
  bool _userDragging = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    _startAutoAdvance();
  }

  void _startAutoAdvance() {
    _autoTimer?.cancel();
    if (widget.banners.length <= 1) return;
    _autoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || _userDragging) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      final next = (_activeIndex + 1) % widget.banners.length;
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 360),
          curve: AppMotion.easeOutStrong,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    final tokens = context.tokens;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final bannerHeight = textScale > 1.15 ? 176.0 : 154.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: bannerHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification) {
                _userDragging = true;
              } else if (notification is ScrollEndNotification) {
                _userDragging = false;
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.banners.length,
              onPageChanged: (index) {
                if (mounted) setState(() => _activeIndex = index);
              },
              itemBuilder: (context, index) {
                final item = widget.banners[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _PromoBannerCard(
                    banner: item,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      widget.onBannerTap(item);
                    },
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.banners.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.banners.length; i++)
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppMotion.micro,
                  curve: AppMotion.easeOutStrong,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 6,
                  width: i == _activeIndex ? 22 : 6,
                  decoration: BoxDecoration(
                    color: i == _activeIndex
                        ? tokens.accentCta
                        : tokens.inkMuted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(tokens.pillRadius),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  const _PromoBannerCard({
    required this.banner,
    required this.onTap,
  });

  final PromoBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: '${banner.title}. ${banner.subtitle}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ClipRRect(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                banner.imageAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xFF10243A),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xEB0A192A),
                      Color(0xC70A192A),
                      Color(0x520A192A),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF28C38),
                        borderRadius: BorderRadius.circular(tokens.pillRadius),
                      ),
                      child: Text(
                        banner.badge,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF10243A),
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          banner.title,
                          maxLines: 2,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                banner.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: const Color(0xFFE2E8F0)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              LucideIcons.arrowRight,
                              size: 16,
                              color: Color(0xFFF28C38),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
