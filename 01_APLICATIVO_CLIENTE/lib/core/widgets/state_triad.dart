import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../theme/app_motion.dart';
import '../theme/app_tokens.dart';
import 'app_pressable.dart';
import 'l10n_ext.dart';

/// Skeleton estrutural para listas de cards com suporte automático a Light/Dark e reduced motion.
class AppSkeletonCards extends StatelessWidget {
  const AppSkeletonCards({
    super.key,
    this.itemCount = 3,
    this.cardHeight = 148,
  });

  final int itemCount;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final baseColor = tokens.isDark
        ? const Color(0xFF1C2331)
        : const Color(0xFFE6EBF2);
    final highlightColor = tokens.isDark
        ? const Color(0xFF283246)
        : const Color(0xFFF3F6FA);

    return ExcludeSemantics(
      child: IgnorePointer(
        child: SkeletonizerConfig(
          data: SkeletonizerConfigData(
            brightness: tokens.isDark ? Brightness.dark : Brightness.light,
            effectResolver: (_) => reduceMotion
                ? SolidColorEffect(color: baseColor)
                : ShimmerEffect(
                    baseColor: baseColor,
                    highlightColor: highlightColor,
                  ),
          ),
          child: Skeletonizer(
            enabled: true,
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  itemCount,
                  (index) => Container(
                    margin: EdgeInsets.only(
                      bottom: index == itemCount - 1 ? 0 : 12,
                    ),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(minHeight: cardHeight),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(tokens.cardRadius),
                      border: Border.all(color: tokens.hairline),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  Bone(
                                    width: 72,
                                    height: 20,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(999)),
                                  ),
                                  Bone(
                                    width: 86,
                                    height: 20,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(999)),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Bone(
                                  width: 68,
                                  height: 16,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(6)),
                                ),
                                SizedBox(height: 4),
                                Bone(
                                  width: 48,
                                  height: 10,
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Bone(
                              width: 60,
                              height: 48,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Bone(
                                          width: 52,
                                          height: 14,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(6),
                                          ),
                                        ),
                                        SizedBox(height: 6),
                                        Bone(
                                          width: 64,
                                          height: 10,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 6),
                                    child: Bone(
                                      width: 34,
                                      height: 10,
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(5)),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Bone(
                                          width: 52,
                                          height: 14,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(6),
                                          ),
                                        ),
                                        SizedBox(height: 6),
                                        Bone(
                                          width: 64,
                                          height: 10,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Divider(height: 1),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Bone(
                                    width: 112,
                                    height: 11,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(5)),
                                  ),
                                  SizedBox(height: 5),
                                  Bone(
                                    width: 84,
                                    height: 10,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(5)),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8),
                            Bone(
                              width: 104,
                              height: 36,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                            ),
                          ],
                        ),
                      ],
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

/// Estado vazio humanizado com ilustração vetorial sutil, cópia acolhedora e CTA único.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: tokens.hairline),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BreathingBadge(icon: icon),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            AppButton(
              label: actionLabel!,
              onPressed: onAction,
              variant: AppButtonVariant.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class _BreathingBadge extends StatefulWidget {
  const _BreathingBadge({required this.icon});

  final IconData icon;

  @override
  State<_BreathingBadge> createState() => _BreathingBadgeState();
}

class _BreathingBadgeState extends State<_BreathingBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.enter,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final badge = Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: tokens.accent.withValues(alpha: 0.14),
        shape: BoxShape.circle,
        border: Border.all(color: tokens.accent.withValues(alpha: 0.25)),
      ),
      child: Icon(widget.icon, size: 30, color: tokens.accentText),
    );

    if (reduceMotion) return badge;

    return AppMotion.gentleReveal(
      animation: _controller,
      reduceMotion: false,
      initialScale: 0.92,
      slideOffset: const Offset(0, 0.04),
      child: badge,
    );
  }
}

/// Estado de erro amigável com recuperação direta em um toque.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: tokens.danger.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: tokens.dangerSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.circleAlert,
              size: 26,
              color: tokens.danger,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 16),
          AppButton(
            label: context.l10n.tryAgainButton,
            icon: LucideIcons.refreshCw,
            variant: AppButtonVariant.outline,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
