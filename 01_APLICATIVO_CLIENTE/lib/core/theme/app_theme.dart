import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_tokens.dart';

/// Construtor de temas Light & Dark compostos independentemente + pré-carregamento tipográfico.
abstract final class AppTheme {
  /// Pré-carrega os pesos exatos de `Plus Jakarta Sans` e `Inter` no boot.
  static Future<void> preloadFonts() async {
    try {
      await GoogleFonts.pendingFonts([
        GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        GoogleFonts.inter(fontWeight: FontWeight.w400),
        GoogleFonts.inter(fontWeight: FontWeight.w500),
        GoogleFonts.inter(fontWeight: FontWeight.w600),
        GoogleFonts.inter(fontWeight: FontWeight.w700),
      ]);
    } catch (_) {
      // Em ambientes offline ou testes sem rede, segue com fallback local sem travar o boot.
    }
  }

  /// Tema claro oficial RotaFlow (Porcelain + Navy + Laranja calibrado).
  static ThemeData light([
    TenantThemeConfig tenant = TenantThemeConfig.rotaFlowDefault,
  ]) {
    final tokens = AppBrandTokens.light(tenant);
    return _buildTheme(Brightness.light, tokens);
  }

  /// Tema escuro oficial RotaFlow (composto independentemente para WCAG AA).
  static ThemeData dark([
    TenantThemeConfig tenant = TenantThemeConfig.rotaFlowDefault,
  ]) {
    final tokens = AppBrandTokens.dark(tenant);
    return _buildTheme(Brightness.dark, tokens);
  }

  static ThemeData _buildTheme(Brightness brightness, AppBrandTokens tokens) {
    final baseColorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.brandPrimary,
      onPrimary: tokens.onBrandPrimary,
      secondary: tokens.accentCta,
      onSecondary: tokens.onAccentCta,
      tertiary: tokens.accent,
      onTertiary: tokens.onAccent,
      error: tokens.danger,
      onError:
          brightness == Brightness.light ? Colors.white : const Color(0xFF0B0F17),
      surface: tokens.surface,
      onSurface: tokens.inkPrimary,
      surfaceContainerLowest: tokens.surface,
      surfaceContainerLow: tokens.canvas,
      surfaceContainer: tokens.surfaceMuted,
      surfaceContainerHigh: tokens.surfaceMuted,
      onSurfaceVariant: tokens.inkMuted,
      outline: tokens.controlBorder,
      outlineVariant: tokens.hairline,
    );

    final headingFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final bodyFamily = GoogleFonts.inter().fontFamily;
    final bodyBase = TextStyle(
      fontFamily: bodyFamily,
      color: tokens.inkPrimary,
    );
    final headingBase = TextStyle(
      fontFamily: headingFamily,
      color: tokens.inkPrimary,
    );

    final textTheme = TextTheme(
      displaySmall: headingBase.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.6,
      ),
      headlineMedium: headingBase.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.4,
      ),
      headlineSmall: headingBase.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.25,
        letterSpacing: -0.25,
      ),
      titleLarge: headingBase.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleMedium: headingBase.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      titleSmall: bodyBase.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      bodyLarge: bodyBase.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
      ),
      bodyMedium: bodyBase.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: tokens.inkMuted,
      ),
      bodySmall: bodyBase.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: tokens.inkMuted,
      ),
      labelLarge: bodyBase.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      labelMedium: bodyBase.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
      labelSmall: bodyBase.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: tokens.inkMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseColorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      fontFamily: bodyFamily,
      textTheme: textTheme,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tokens.accentCta,
        selectionColor: tokens.accent.withValues(alpha: 0.25),
        selectionHandleColor: tokens.accentCta,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.surface,
        foregroundColor: tokens.inkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.hairline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceMuted,
        hintStyle: TextStyle(color: tokens.inkMuted, fontSize: 14),
        labelStyle: TextStyle(
          color: tokens.inkMuted,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius),
          borderSide: BorderSide(color: tokens.controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius),
          borderSide: BorderSide(color: tokens.controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius),
          borderSide: BorderSide(color: tokens.accentCta, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius),
          borderSide: BorderSide(color: tokens.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.controlRadius),
          borderSide: BorderSide(color: tokens.danger, width: 2.0),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(4),
        radius: const Radius.circular(8),
        thumbColor: WidgetStatePropertyAll(
          tokens.inkMuted.withValues(alpha: 0.35),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        backgroundColor:
            tokens.isDark ? const Color(0xFF1E2636) : const Color(0xFF0F172A),
        contentTextStyle: bodyBase.copyWith(
          color: const Color(0xFFF8FAFC),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: const Color(0xFFFB923C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: tokens.isDark
                ? const Color(0x28FFFFFF)
                : const Color(0x18FFFFFF),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: tokens.controlBorder,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.heroRadius),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          side: BorderSide(color: tokens.hairline),
        ),
      ),
      extensions: [tokens],
    );
  }
}
