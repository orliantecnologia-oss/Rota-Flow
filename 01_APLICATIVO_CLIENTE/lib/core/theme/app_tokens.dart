import 'package:flutter/material.dart';

/// Configuração de marca multi-tenant aplicável em tempo de execução.
@immutable
class TenantThemeConfig {
  const TenantThemeConfig({
    required this.brandName,
    required this.tagline,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    this.supportWhatsapp = '5522999990000',
  });

  /// Nome comercial da transportadora.
  final String brandName;

  /// Slogan exibido na marca.
  final String tagline;

  /// Cor institucional primária.
  final Color primaryColor;

  /// Cor institucional secundária.
  final Color secondaryColor;

  /// Cor de destaque e ação.
  final Color accentColor;

  /// Telefone oficial de suporte via WhatsApp.
  final String supportWhatsapp;

  /// Configuração padrão da RotaFlow.
  static const TenantThemeConfig rotaFlowDefault = TenantThemeConfig(
    brandName: 'RotaFlow',
    tagline: 'Sua próxima viagem começa aqui.',
    primaryColor: Color(0xFF10243A),
    secondaryColor: Color(0xFF173D59),
    accentColor: Color(0xFFF28C38),
  );
}

/// Tokens semânticos oficiais (Padrão SuperRap Benchmark) calibrados para WCAG AA.
@immutable
class AppBrandTokens extends ThemeExtension<AppBrandTokens> {
  const AppBrandTokens({
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.brandPrimary,
    required this.onBrandPrimary,
    required this.brandSecondary,
    required this.accent,
    required this.onAccent,
    required this.accentCta,
    required this.onAccentCta,
    required this.accentText,
    required this.inkPrimary,
    required this.inkMuted,
    required this.hairline,
    required this.controlBorder,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.danger,
    required this.dangerSurface,
    required this.heroRadius,
    required this.cardRadius,
    required this.controlRadius,
    required this.pillRadius,
    required this.cardShadow,
  });

  final bool isDark;
  final Color canvas;
  final Color surface;
  final Color surfaceMuted;
  final Color brandPrimary;
  final Color onBrandPrimary;
  final Color brandSecondary;
  final Color accent;
  final Color onAccent;
  final Color accentCta;
  final Color onAccentCta;
  final Color accentText;
  final Color inkPrimary;
  final Color inkMuted;
  final Color hairline;
  final Color controlBorder;
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color warningSurface;
  final Color danger;
  final Color dangerSurface;
  final double heroRadius;
  final double cardRadius;
  final double controlRadius;
  final double pillRadius;
  final List<BoxShadow> cardShadow;

  /// Calcula cor de texto com contraste garantido sobre qualquer cor dinâmica de tenant.
  static Color contrastForeground(Color background) {
    return background.computeLuminance() > 0.179
        ? const Color(0xFF0F172A)
        : Colors.white;
  }

  /// Paleta clara Porcelain + Navy + Laranja calibrada (>= 4.5:1).
  factory AppBrandTokens.light([
    TenantThemeConfig tenant = TenantThemeConfig.rotaFlowDefault,
  ]) {
    final primary = tenant.primaryColor;
    final accent = tenant.accentColor;
    return AppBrandTokens(
      isDark: false,
      canvas: const Color(0xFFF6F7FB),
      surface: const Color(0xFFFFFFFF),
      surfaceMuted: const Color(0xFFEEF1F7),
      brandPrimary: primary,
      onBrandPrimary: contrastForeground(primary),
      brandSecondary: tenant.secondaryColor,
      accent: accent,
      onAccent: contrastForeground(accent),
      accentCta: const Color(0xFFC2410C),
      onAccentCta: Colors.white,
      accentText: const Color(0xFFB84A06),
      inkPrimary: const Color(0xFF0F172A),
      inkMuted: const Color(0xFF3E4C5E),
      hairline: const Color(0xFFE2E8F0),
      controlBorder: const Color(0xFF475569),
      success: const Color(0xFF047857),
      successSurface: const Color(0xFFECFDF5),
      warning: const Color(0xFFB45309),
      warningSurface: const Color(0xFFFFFBEB),
      danger: const Color(0xFFB91C1C),
      dangerSurface: const Color(0xFFFEF2F2),
      heroRadius: 24,
      cardRadius: 20,
      controlRadius: 14,
      pillRadius: 999,
      cardShadow: const [
        BoxShadow(
          color: Color(0x0A0F172A),
          offset: Offset(0, 1),
          blurRadius: 2,
        ),
        BoxShadow(
          color: Color(0x0D0F172A),
          offset: Offset(0, 4),
          blurRadius: 12,
          spreadRadius: -2,
        ),
        BoxShadow(
          color: Color(0x0F0F172A),
          offset: Offset(0, 14),
          blurRadius: 28,
          spreadRadius: -8,
        ),
      ],
    );
  }

  /// Paleta escura composta independentemente (nunca inversão mecânica).
  factory AppBrandTokens.dark([
    TenantThemeConfig tenant = TenantThemeConfig.rotaFlowDefault,
  ]) {
    return AppBrandTokens(
      isDark: true,
      canvas: const Color(0xFF0B0F17),
      surface: const Color(0xFF141923),
      surfaceMuted: const Color(0xFF1C2331),
      brandPrimary: tenant.secondaryColor,
      onBrandPrimary: const Color(0xFFF8FAFC),
      brandSecondary: const Color(0xFF1E3A5F),
      accent: const Color(0xFFFB923C),
      onAccent: const Color(0xFF0B0F17),
      accentCta: const Color(0xFFF28C38),
      onAccentCta: const Color(0xFF0B0F17),
      accentText: const Color(0xFFFDBA74),
      inkPrimary: const Color(0xFFF8FAFC),
      inkMuted: const Color(0xFF94A3B8),
      hairline: const Color(0x1FFFFFFF),
      controlBorder: const Color(0xFF64748B),
      success: const Color(0xFF34D399),
      successSurface: const Color(0xFF064E3B),
      warning: const Color(0xFFFBBF24),
      warningSurface: const Color(0xFF451A03),
      danger: const Color(0xFFF87171),
      dangerSurface: const Color(0xFF450A0A),
      heroRadius: 24,
      cardRadius: 20,
      controlRadius: 14,
      pillRadius: 999,
      cardShadow: const [
        BoxShadow(
          color: Color(0x4D000000),
          offset: Offset(0, 6),
          blurRadius: 18,
          spreadRadius: -6,
        ),
      ],
    );
  }

  @override
  AppBrandTokens copyWith({
    bool? isDark,
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? brandPrimary,
    Color? onBrandPrimary,
    Color? brandSecondary,
    Color? accent,
    Color? onAccent,
    Color? accentCta,
    Color? onAccentCta,
    Color? accentText,
    Color? inkPrimary,
    Color? inkMuted,
    Color? hairline,
    Color? controlBorder,
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
    Color? danger,
    Color? dangerSurface,
    double? heroRadius,
    double? cardRadius,
    double? controlRadius,
    double? pillRadius,
    List<BoxShadow>? cardShadow,
  }) {
    return AppBrandTokens(
      isDark: isDark ?? this.isDark,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      onBrandPrimary: onBrandPrimary ?? this.onBrandPrimary,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentCta: accentCta ?? this.accentCta,
      onAccentCta: onAccentCta ?? this.onAccentCta,
      accentText: accentText ?? this.accentText,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkMuted: inkMuted ?? this.inkMuted,
      hairline: hairline ?? this.hairline,
      controlBorder: controlBorder ?? this.controlBorder,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      heroRadius: heroRadius ?? this.heroRadius,
      cardRadius: cardRadius ?? this.cardRadius,
      controlRadius: controlRadius ?? this.controlRadius,
      pillRadius: pillRadius ?? this.pillRadius,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppBrandTokens lerp(ThemeExtension<AppBrandTokens>? other, double t) {
    if (other is! AppBrandTokens) return this;
    return AppBrandTokens(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      onBrandPrimary: Color.lerp(onBrandPrimary, other.onBrandPrimary, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentCta: Color.lerp(accentCta, other.accentCta, t)!,
      onAccentCta: Color.lerp(onAccentCta, other.onAccentCta, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      heroRadius: _lerpDouble(heroRadius, other.heroRadius, t),
      cardRadius: _lerpDouble(cardRadius, other.cardRadius, t),
      controlRadius: _lerpDouble(controlRadius, other.controlRadius, t),
      pillRadius: _lerpDouble(pillRadius, other.pillRadius, t),
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
    );
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}

/// Atalho ergonômico para acessar os tokens da marca no `BuildContext`.
extension AppBrandTokensContext on BuildContext {
  AppBrandTokens get tokens => Theme.of(this).extension<AppBrandTokens>()!;
}
