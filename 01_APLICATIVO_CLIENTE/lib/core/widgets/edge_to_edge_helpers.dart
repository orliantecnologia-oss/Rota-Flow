import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_motion.dart';

/// Retorna padding inferior dinâmico para listas rolarem sob a barra de navegação Android.
EdgeInsets edgeToEdgeListPadding(
  BuildContext context, {
  double horizontal = 16,
  double top = 12,
  double extraBottom = 24,
}) {
  return EdgeInsets.only(
    left: horizontal,
    right: horizontal,
    top: top,
    bottom: MediaQuery.viewPaddingOf(context).bottom + extraBottom,
  );
}

/// Fade suave na borda direita de listas horizontais para evidenciar rolagem contínua.
class HorizontalEdgeFade extends StatelessWidget {
  const HorizontalEdgeFade({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (Rect bounds) => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Colors.white, Colors.white, Colors.transparent],
        stops: [0.0, 0.90, 1.0],
      ).createShader(bounds),
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}

/// Fade progressivo sob a barra de status em telas roláveis sem AppBar tradicional.
class TopEdgeFade extends StatelessWidget {
  const TopEdgeFade({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.viewPaddingOf(context).top;
    if (topInset <= 0) return child;
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        final fadeStop = (topInset / bounds.height).clamp(0.02, 0.14);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Colors.transparent, Colors.white, Colors.white],
          stops: [0.0, fadeStop, 1.0],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}

/// Abre um ModalBottomSheet removendo foco prévio do teclado e aplicando feedback tátil.
Future<T?> showCraftBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  HapticFeedback.lightImpact();
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    sheetAnimationStyle: reduceMotion
        ? const AnimationStyle(
            duration: Duration(milliseconds: 140),
            reverseDuration: Duration(milliseconds: 120),
          )
        : const AnimationStyle(
            duration: AppMotion.sheetEnter,
            reverseDuration: AppMotion.sheetExit,
            curve: AppMotion.easeDrawer,
            reverseCurve: AppMotion.easeOutStrong,
          ),
    builder: builder,
  );
}
