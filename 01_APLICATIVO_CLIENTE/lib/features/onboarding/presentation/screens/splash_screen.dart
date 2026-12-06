import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/exports.dart';

/// Tela de abertura fluida conectada à Splash Nativa Android 12+.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    // Precache das imagens essenciais durante o primeiro frame para zero flash no Onboarding/Home.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final asset in const [
        'assets/images/banana-bus-hero.jpg',
        'assets/images/banana-onboarding-seats.jpg',
        'assets/images/banana-onboarding-ticket.jpg',
      ]) {
        unawaited(precacheImage(AssetImage(asset), context));
      }
    });

    _navTimer = Timer(const Duration(milliseconds: 850), _advance);
  }

  void _advance() {
    if (!mounted) return;
    final seen = ref.read(localPrefsProvider).hasSeenOnboarding;
    context.go(seen ? '/home' : '/onboarding');
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0B0F17) : const Color(0xFF10243A);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: bg,
        body: Stack(
          children: [
            // Ilustração vetorial sutil da estrada no rodapé
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 200,
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: _RoadDecorationPainter(),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 16),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const RotaFlowLogo(
                            variant: RotaFlowLogoVariant.light,
                            size: RotaFlowLogoSize.lg,
                          ),
                          const SizedBox(height: 18),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 250),
                            child: Text.rich(
                              TextSpan(
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: const Color(0xFFE2E8F0),
                                      fontWeight: FontWeight.w500,
                                    ),
                                children: const [
                                  TextSpan(text: 'Sua próxima viagem começa '),
                                  TextSpan(
                                    text: 'aqui.',
                                    style: TextStyle(
                                      color: Color(0xFFF28C38),
                                      fontWeight: FontWeight.w700,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      Semantics(
                        label: l10n.loadingAppSemantics,
                        child: reduceMotion
                            ? const SizedBox(height: 12)
                            : AnimatedBuilder(
                                animation: _pulseController,
                                builder: (context, _) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: List.generate(4, (i) {
                                      final active =
                                          ((_pulseController.value * 4).floor() %
                                                  4) ==
                                              i;
                                      return AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        width: active ? 16 : 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: active
                                              ? const Color(0xFFF28C38)
                                              : Colors.white
                                                  .withValues(alpha: 0.35),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      );
                                    }),
                                  );
                                },
                              ),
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

class _RoadDecorationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = const Color(0x223B82F6)
      ..strokeWidth = 28
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.08, size.height)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.55,
        size.width * 0.65,
        size.height * 0.42,
        size.width * 1.02,
        size.height * 0.28,
      );
    canvas.drawPath(path, outerPaint);

    final centerPaint = Paint()
      ..color = const Color(0x3360A5FA)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dashPath = Path()
      ..moveTo(size.width * 0.22, size.height)
      ..cubicTo(
        size.width * 0.44,
        size.height * 0.62,
        size.width * 0.70,
        size.height * 0.50,
        size.width * 1.02,
        size.height * 0.38,
      );
    canvas.drawPath(dashPath, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
