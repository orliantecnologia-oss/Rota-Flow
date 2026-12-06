import 'package:flutter/material.dart';

/// Evita exibição de `"null"` ou textos vazios vindos de APIs/modelos.
extension SafeDisplayString on String? {
  String orPlaceholder([String fallback = '—']) {
    final trimmed = this?.trim();
    if (trimmed == null || trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
      return fallback;
    }
    return trimmed;
  }
}

/// Aplica dígitos tabulares (`tnum`) em preços, contadores, poltronas e cronômetros.
extension TabularTextStyle on TextStyle {
  TextStyle get tabular => copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
