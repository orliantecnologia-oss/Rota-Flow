import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/exports.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.imageAsset,
    required this.titleStart,
    required this.titleHighlight,
    required this.description,
    required this.ctaLabel,
    required this.containFit,
  });

  final String imageAsset;
  final String titleStart;
  final String titleHighlight;
  final String description;
  final String ctaLabel;
  final bool containFit;
}

/// Fluxo de apresentação em 3 etapas com botão "Pular" e persistência local.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _step = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    unawaited(HapticFeedback.lightImpact());
    await ref.read(localPrefsProvider).setOnboardingSeen(true);
    if (mounted) context.go('/home');
  }

  Future<void> _next(int totalSteps) async {
    if (_step < totalSteps - 1) {
      unawaited(HapticFeedback.selectionClick());
      final target = _step + 1;
      if (MediaQuery.disableAnimationsOf(context)) {
        _pageController.jumpToPage(target);
      } else {
        await _pageController.animateToPage(
          target,
          duration: const Duration(milliseconds: 280),
          curve: AppMotion.easeOutStrong,
        );
      }
    } else {
      await _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final slides = [
      _OnboardingSlide(
        imageAsset: 'assets/images/banana-bus-hero.jpg',
        titleStart: l10n.onboardingTitle1Start,
        titleHighlight: l10n.onboardingTitle1Highlight,
        description: l10n.onboardingDesc1,
        ctaLabel: l10n.continueButton,
        containFit: false,
      ),
      _OnboardingSlide(
        imageAsset: 'assets/images/banana-onboarding-seats.jpg',
        titleStart: l10n.onboardingTitle2Start,
        titleHighlight: l10n.onboardingTitle2Highlight,
        description: l10n.onboardingDesc2,
        ctaLabel: l10n.continueButton,
        containFit: true,
      ),
      _OnboardingSlide(
        imageAsset: 'assets/images/banana-onboarding-ticket.jpg',
        titleStart: l10n.onboardingTitle3Start,
        titleHighlight: l10n.onboardingTitle3Highlight,
        description: l10n.onboardingDesc3,
        ctaLabel: l10n.startNowButton,
        containFit: false,
      ),
    ];

    final current = slides[_step];

    return Scaffold(
      backgroundColor: tokens.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Barra superior com marca e "Pular"
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RotaFlowLogo(
                        variant: tokens.isDark
                            ? RotaFlowLogoVariant.light
                            : RotaFlowLogoVariant.dark,
                        size: RotaFlowLogoSize.sm,
                      ),
                      TextButton(
                        onPressed: _finish,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: tokens.inkPrimary,
                        ),
                        child: Text(
                          '${l10n.skipButton} ›',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Conteúdo deslizável
            Expanded(
              child: LayoutBuilder(
                builder: (context, viewport) {
                  final maxImgHeight = math.max(
                    150.0,
                    math.min(310.0, viewport.maxHeight * 0.48),
                  );
                  return PageView.builder(
                    controller: _pageController,
                    itemCount: slides.length,
                    onPageChanged: (index) => setState(() => _step = index),
                    itemBuilder: (context, index) {
                      final slide = slides[index];
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Column(
                              children: [
                                const SizedBox(height: 8),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: 440,
                                    maxHeight: maxImgHeight,
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 4 / 3,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: slide.containFit
                                            ? Colors.white
                                            : tokens.surfaceMuted,
                                        borderRadius: BorderRadius.circular(
                                          tokens.heroRadius,
                                        ),
                                        border: Border.all(color: tokens.hairline),
                                        boxShadow: tokens.cardShadow,
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Image.asset(
                                        slide.imageAsset,
                                        fit: slide.containFit
                                            ? BoxFit.contain
                                            : BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Center(
                                          child: Icon(LucideIcons.bus, size: 48),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 22),
                                AnimatedSwitcher(
                                  duration: reduceMotion
                                      ? const Duration(milliseconds: 140)
                                      : AppMotion.enter,
                                  reverseDuration: AppMotion.exit,
                                  transitionBuilder: (child, anim) =>
                                      AppMotion.gentleReveal(
                                    animation: anim,
                                    reduceMotion: reduceMotion,
                                    slideOffset: const Offset(0, 0.04),
                                    child: child,
                                  ),
                                  child: Column(
                                    key: ValueKey('slide_copy_$_step'),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8),
                                        child: Text.rich(
                                          TextSpan(
                                            style: Theme.of(context)
                                                .textTheme
                                                .displaySmall
                                                ?.copyWith(fontSize: 27),
                                            children: [
                                              TextSpan(text: slide.titleStart),
                                              TextSpan(
                                                text: slide.titleHighlight,
                                                style: TextStyle(
                                                  color: tokens.accentText,
                                                ),
                                              ),
                                            ],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 360),
                                        child: Text(
                                          slide.description,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                color: tokens.inkMuted,
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Controles do rodapé
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < slides.length; i++)
                            Semantics(
                              button: true,
                              selected: i == _step,
                              label: 'Etapa ${i + 1} de ${slides.length}',
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    unawaited(HapticFeedback.selectionClick());
                                    if (reduceMotion) {
                                      _pageController.jumpToPage(i);
                                    } else {
                                      unawaited(_pageController.animateToPage(
                                        i,
                                        duration: AppMotion.enter,
                                        curve: AppMotion.easeOutStrong,
                                      ));
                                    }
                                  },
                                  child: SizedBox(
                                    height: 48,
                                    child: Center(
                                      child: AnimatedContainer(
                                        duration: reduceMotion
                                            ? Duration.zero
                                            : AppMotion.micro,
                                        curve: AppMotion.easeOutStrong,
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        height: 10,
                                        width: i == _step ? 28 : 10,
                                        decoration: BoxDecoration(
                                          color: i == _step
                                              ? tokens.accentCta
                                              : tokens.hairline,
                                          borderRadius: BorderRadius.circular(
                                              tokens.pillRadius),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppButton(
                        label: current.ctaLabel,
                        trailingIcon: LucideIcons.arrowRight,
                        fullWidth: true,
                        onPressed: () => _next(slides.length),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
