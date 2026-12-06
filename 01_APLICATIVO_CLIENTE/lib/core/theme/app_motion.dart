import 'package:flutter/material.dart';

/// Sistema canônico de curvas, durações e física de molas seguindo Design Engineering
/// (Emil Kowalski): zero `ease-in`, saída sempre mais rápida que entrada e respeito a reduced motion.
abstract final class AppMotion {
  /// Curva forte de resposta e entrada (`cubic-bezier(0.23, 1, 0.32, 1)`).
  static const Curve easeOutStrong = Cubic(0.23, 1.0, 0.32, 1.0);

  /// Curva forte para deslocamentos e transições contínuas em tela (`cubic-bezier(0.77, 0, 0.175, 1)`).
  static const Curve easeInOutStrong = Cubic(0.77, 0.0, 0.175, 1.0);

  /// Curva estilo gaveta/sheet nativa (`cubic-bezier(0.32, 0.72, 0, 1)`).
  static const Curve easeDrawer = Cubic(0.32, 0.72, 0.0, 1.0);

  /// Curva sutil para tintes de hover/estado (`Curves.ease`).
  static const Curve easeHover = Curves.ease;

  /// Feedback imediato de toque/pressionamento (`140ms`).
  static const Duration press = Duration(milliseconds: 140);

  /// Transição de hover em ponteiro fino (`150ms`).
  static const Duration hover = Duration(milliseconds: 150);

  /// Micro-transições de seletores, pílulas e poltronas (`180ms`).
  static const Duration micro = Duration(milliseconds: 180);

  /// Entrada de conteúdo e swaps (`240ms`, abaixo do teto de 300ms).
  static const Duration enter = Duration(milliseconds: 240);

  /// Saída assimétrica mais ágil que a entrada (`150ms`).
  static const Duration exit = Duration(milliseconds: 150);

  /// Abertura de BottomSheet com sensação física (`380ms`).
  static const Duration sheetEnter = Duration(milliseconds: 380);

  /// Fechamento de BottomSheet rápido e limpo (`260ms`).
  static const Duration sheetExit = Duration(milliseconds: 260);

  /// Escala tátil sutil ao pressionar controles (`0.97`).
  static const double pressScale = 0.97;

  /// Mola física para momentos raros de celebração/confirmação (`bounce: 0.22`).
  static final SpringDescription delightSpring =
      SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 460),
    bounce: 0.22,
  );

  /// Retorna `duration` normal ou `Duration.zero` quando `disableAnimations` está ativo.
  static Duration pickDuration(BuildContext context, Duration normal) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
  }

  /// Cria uma animação de entrada GPU (`Opacity` + `Scale(0.95 -> 1.0)` + leve subida) sem `scale(0)`.
  static Widget gentleReveal({
    required Animation<double> animation,
    required bool reduceMotion,
    required Widget child,
    double initialScale = 0.96,
    Offset slideOffset = const Offset(0, 0.03),
  }) {
    final fade = CurvedAnimation(parent: animation, curve: easeOutStrong);
    if (reduceMotion) {
      return FadeTransition(opacity: fade, child: child);
    }
    final scale = Tween<double>(begin: initialScale, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: easeOutStrong),
    );
    final slide = Tween<Offset>(begin: slideOffset, end: Offset.zero).animate(
      CurvedAnimation(parent: animation, curve: easeOutStrong),
    );
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: ScaleTransition(scale: scale, child: child),
      ),
    );
  }
}

/// Centraliza e limita a largura máxima de leitura/cards em telas largas (Web/Tablet) sem alterar mobile (< 600dp).
class CraftResponsiveWidth extends StatelessWidget {
  const CraftResponsiveWidth({
    super.key,
    required this.child,
    this.maxWidth = 760,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Entrada coreografada não-uniforme (Emil Kowalski `choreograph`):
/// atrasos curtos decrescentes apenas nos primeiros itens, jamais bloqueia cliques e
/// respeita `disableAnimations` instantaneamente.
class CraftStaggeredItem extends StatefulWidget {
  const CraftStaggeredItem({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<CraftStaggeredItem> createState() => _CraftStaggeredItemState();
}

class _CraftStaggeredItemState extends State<CraftStaggeredItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static int _delayMsFor(int index) {
    return switch (index) {
      0 => 0,
      1 => 40,
      2 => 70,
      3 => 95,
      _ => 0,
    };
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.enter,
    );
    final delayMs = _delayMsFor(widget.index);
    if (delayMs == 0 || widget.index > 3) {
      _controller.value = 1.0;
    } else {
      Future<void>.delayed(Duration(milliseconds: delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || widget.index == 0 || widget.index > 3) {
      return widget.child;
    }
    return AppMotion.gentleReveal(
      animation: _controller,
      reduceMotion: false,
      initialScale: 0.985,
      slideOffset: const Offset(0, 0.025),
      child: widget.child,
    );
  }
}
