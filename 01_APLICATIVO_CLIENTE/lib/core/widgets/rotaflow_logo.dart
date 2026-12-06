import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

enum RotaFlowLogoVariant { light, dark }

enum RotaFlowLogoSize { sm, md, lg }

/// Marca vetorial oficial da RotaFlow desenhada via [CustomPaint].
class RotaFlowLogo extends StatelessWidget {
  const RotaFlowLogo({
    super.key,
    this.variant = RotaFlowLogoVariant.dark,
    this.size = RotaFlowLogoSize.md,
  });

  final RotaFlowLogoVariant variant;
  final RotaFlowLogoSize size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final iconHeight = switch (size) {
      RotaFlowLogoSize.sm => 28.0,
      RotaFlowLogoSize.md => 36.0,
      RotaFlowLogoSize.lg => 48.0,
    };
    final fontSize = switch (size) {
      RotaFlowLogoSize.sm => 18.0,
      RotaFlowLogoSize.md => 21.0,
      RotaFlowLogoSize.lg => 30.0,
    };
    final primaryTextColor = variant == RotaFlowLogoVariant.light
        ? Colors.white
        : tokens.inkPrimary;
    final markColor = variant == RotaFlowLogoVariant.light
        ? Colors.white
        : (tokens.isDark ? Colors.white : const Color(0xFF10243A));
    final accentColor = variant == RotaFlowLogoVariant.light
        ? const Color(0xFFFB923C)
        : tokens.accentText;

    final wordStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
      letterSpacing: -0.6,
      height: 1.0,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: CustomPaint(
            size: Size(iconHeight * 1.12, iconHeight),
            painter: _RotaFlowMarkPainter(
              primaryColor: markColor,
              accentColor: const Color(0xFFF28C38),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          container: true,
          child: Text(
            'Rota',
            style: wordStyle.copyWith(color: primaryTextColor),
          ),
        ),
        Semantics(
          container: true,
          child: Text(
            'Flow',
            style: wordStyle.copyWith(color: accentColor),
          ),
        ),
      ],
    );
  }
}

class _RotaFlowMarkPainter extends CustomPainter {
  const _RotaFlowMarkPainter({
    required this.primaryColor,
    required this.accentColor,
  });

  final Color primaryColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 64.0;
    final sy = size.height / 56.0;

    Offset pt(double x, double y) => Offset(x * sx, y * sy);

    // Faixa laranja dinâmica simulando a estrada em perspectiva
    final road = Path()
      ..moveTo(5 * sx, 49 * sy)
      ..cubicTo(14 * sx, 27 * sy, 31 * sx, 14 * sy, 58 * sx, 9 * sy)
      ..lineTo(60 * sx, 15 * sy)
      ..cubicTo(36 * sx, 22 * sy, 24 * sx, 32 * sy, 18 * sx, 49 * sy)
      ..close();

    canvas.drawPath(road, Paint()..color = accentColor);

    // Linha tracejada branca da estrada
    final dashPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2 * sx
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 4; i++) {
      final t1 = i * 0.25;
      final t2 = t1 + 0.13;
      final p1 = _evalRoad(t1, pt);
      final p2 = _evalRoad(t2, pt);
      canvas.drawLine(p1, p2, dashPaint);
    }

    // Monograma "R" estilizado com recorte interno limpo
    final rPath = Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(22 * sx, 10 * sy)
      ..lineTo(42 * sx, 10 * sy)
      ..cubicTo(53 * sx, 10 * sy, 57 * sx, 15 * sy, 57 * sx, 22 * sy)
      ..cubicTo(57 * sx, 28.5 * sy, 52.5 * sx, 33 * sy, 46 * sx, 35 * sy)
      ..lineTo(56 * sx, 49 * sy)
      ..lineTo(44 * sx, 49 * sy)
      ..lineTo(36 * sx, 36.5 * sy)
      ..lineTo(30 * sx, 36.5 * sy)
      ..lineTo(26.5 * sx, 49 * sy)
      ..lineTo(16.5 * sx, 49 * sy)
      ..close()
      ..moveTo(31.5 * sx, 17 * sy)
      ..lineTo(41.5 * sx, 17 * sy)
      ..cubicTo(47 * sx, 17 * sy, 48.5 * sx, 19.2 * sy, 48.5 * sx, 22.5 * sy)
      ..cubicTo(48.5 * sx, 26 * sy, 46.5 * sx, 28.5 * sy, 41.5 * sx, 28.5 * sy)
      ..lineTo(29 * sx, 28.5 * sy)
      ..close();

    canvas.drawPath(rPath, Paint()..color = primaryColor);
  }

  Offset _evalRoad(double t, Offset Function(double, double) pt) {
    final p0 = pt(11.5, 47.5);
    final p1 = pt(19, 29);
    final p2 = pt(33, 18.5);
    final p3 = pt(55.5, 12);
    final u = 1.0 - t;
    return Offset(
      u * u * u * p0.dx +
          3 * u * u * t * p1.dx +
          3 * u * t * t * p2.dx +
          t * t * t * p3.dx,
      u * u * u * p0.dy +
          3 * u * u * t * p1.dy +
          3 * u * t * t * p2.dy +
          t * t * t * p3.dy,
    );
  }

  @override
  bool shouldRepaint(covariant _RotaFlowMarkPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
