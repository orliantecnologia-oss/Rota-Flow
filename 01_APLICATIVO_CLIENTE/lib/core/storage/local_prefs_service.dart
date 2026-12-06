import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Chaves não sensíveis armazenadas localmente no dispositivo.
abstract final class PrefsKeys {
  static const String onboardingSeen = 'rotaflow.onboarding_seen';
  static const String themeMode = 'rotaflow.theme_mode';
  static const String avatarPath = 'rotaflow.avatar_path';
  static const String dismissedNotifications = 'rotaflow.dismissed_notifications';
}

/// Gerencia preferências locais do usuário (tema, onboarding e foto de perfil).
class LocalPrefsService {
  LocalPrefsService(this._prefs);

  final SharedPreferences _prefs;

  /// Retorna `true` se o usuário já concluiu ou pulou a apresentação inicial.
  bool get hasSeenOnboarding => _prefs.getBool(PrefsKeys.onboardingSeen) ?? false;

  /// Persiste a conclusão do onboarding.
  Future<void> setOnboardingSeen(bool value) =>
      _prefs.setBool(PrefsKeys.onboardingSeen, value);

  /// Retorna o modo de tema escolhido pelo usuário.
  ThemeMode get themeMode {
    final raw = _prefs.getString(PrefsKeys.themeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  /// Persiste o modo de tema escolhido.
  Future<void> setThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _prefs.setString(PrefsKeys.themeMode, value);
  }

  /// Caminho local da foto de perfil selecionada via Câmera ou Galeria.
  String? get avatarPath => _prefs.getString(PrefsKeys.avatarPath);

  /// Atualiza ou remove o caminho local da foto de perfil.
  Future<void> setAvatarPath(String? path) {
    if (path == null || path.isEmpty) {
      return _prefs.remove(PrefsKeys.avatarPath);
    }
    return _prefs.setString(PrefsKeys.avatarPath, path);
  }
}
