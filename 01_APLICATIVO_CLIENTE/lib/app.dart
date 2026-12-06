import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/exports.dart';
import 'core/router/app_router.dart';
import 'l10n/app_localizations.dart';

/// Aplicação raiz RotaFlow com temas claro/escuro independentes, i18n PT-BR e escala segura.
class RotaFlowApp extends ConsumerWidget {
  const RotaFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final tenant = ref.watch(tenantThemeConfigProvider);

    return MaterialApp.router(
      title: tenant.brandName,
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _RotaFlowScrollBehavior(),
      themeMode: themeMode,
      theme: AppTheme.light(tenant),
      darkTheme: AppTheme.dark(tenant),
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('pt'),
      ],
      locale: const Locale('pt', 'BR'),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final safeScaler = mq.textScaler.clamp(
          minScaleFactor: 0.90,
          maxScaleFactor: 1.35,
        );
        return MediaQuery(
          data: mq.copyWith(textScaler: safeScaler),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}

class _RotaFlowScrollBehavior extends MaterialScrollBehavior {
  const _RotaFlowScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
