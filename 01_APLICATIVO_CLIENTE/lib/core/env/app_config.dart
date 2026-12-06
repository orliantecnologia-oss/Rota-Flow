import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Ambientes canônicos suportados pelo aplicativo.
enum AppEnvironment {
  development('development'),
  staging('staging'),
  production('production');

  const AppEnvironment(this.wireName);

  /// Identificador textual usado em `--dart-define=APP_ENV=...`.
  final String wireName;

  /// Converte uma string de ambiente para [AppEnvironment], retornando `null` se inválida.
  static AppEnvironment? tryParse(String value) {
    final normalized = value.trim().toLowerCase();
    for (final env in values) {
      if (env.wireName == normalized) return env;
    }
    return null;
  }
}

/// Configuração imutável carregada uma única vez na inicialização do app.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.tenantSlug,
  });

  /// Ambiente atual de execução.
  final AppEnvironment environment;

  /// URL pública do projeto Supabase (opcional quando operando em motor local).
  final String supabaseUrl;

  /// Chave pública anônima do Supabase (opcional quando operando em motor local).
  final String supabaseAnonKey;

  /// Identificador do tenant padrão (white-label).
  final String tenantSlug;

  /// Indica se a integração remota com Supabase está configurada.
  bool get hasSupabaseConfig =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  /// Carrega e valida a configuração de ambiente garantindo consistência com `appFlavor`.
  factory AppConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment(
      'APP_ENV',
      defaultValue: kReleaseMode ? 'production' : 'development',
    );
    final parsedEnv = AppEnvironment.tryParse(rawEnv);
    if (parsedEnv == null) {
      throw StateError('APP_ENV inválido: "$rawEnv".');
    }

    const nativeFlavor = appFlavor;
    if (nativeFlavor != null && nativeFlavor.isNotEmpty) {
      final parsedFlavor = AppEnvironment.tryParse(nativeFlavor);
      if (parsedFlavor != null && parsedFlavor != parsedEnv && kReleaseMode) {
        throw StateError(
          'Divergência entre flavor nativo ($nativeFlavor) e APP_ENV ($rawEnv).',
        );
      }
    }

    return AppConfig(
      environment: parsedEnv,
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
      tenantSlug: const String.fromEnvironment(
        'TENANT_SLUG',
        defaultValue: 'rotaflow-express',
      ),
    );
  }
}
