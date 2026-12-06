import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rotaflow_app/core/exports.dart';

Widget _wrapWithTheme(Widget child, {bool dark = false}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  group('Emil Design Engineering & Break-UI Gates', () {
    testWidgets(
        'AppButton mantém exatamente a mesma largura durante isLoading (zero layout shift)',
        (tester) async {
      var loading = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return _wrapWithTheme(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    key: const ValueKey('shift_btn'),
                    label: 'Confirmar reserva',
                    isLoading: loading,
                    onPressed: () => setState(() => loading = !loading),
                  ),
                ],
              ),
            );
          },
        ),
      );

      final beforeSize =
          tester.getSize(find.byKey(const ValueKey('shift_btn')));
      await tester.tap(find.byKey(const ValueKey('shift_btn')));
      await tester.pump();
      final duringSize =
          tester.getSize(find.byKey(const ValueKey('shift_btn')));

      expect(duringSize.width, equals(beforeSize.width));
      expect(duringSize.height, equals(beforeSize.height));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
        'AppHoldConfirmButton cancela toque curto e confirma ao segurar',
        (tester) async {
      var confirmed = false;
      await tester.pumpWidget(
        _wrapWithTheme(
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppHoldConfirmButton(
              label: 'Confirmar cancelamento',
              holdDuration: const Duration(milliseconds: 500),
              onConfirmed: () => confirmed = true,
            ),
          ),
        ),
      );

      // Toque breve (release antes do hold completo) NÃO deve confirmar
      final gestureShort = await tester.startGesture(
        tester.getCenter(find.byType(AppHoldConfirmButton)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await gestureShort.up();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(confirmed, isFalse);

      // Segurar até completar confirma exatamente uma vez
      final gestureFull = await tester.startGesture(
        tester.getCenter(find.byType(AppHoldConfirmButton)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 550));
      await gestureFull.up();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
    });

    testWidgets(
        'UserAvatarWidget trata emojis, partículas e espaços extras com segurança (break-ui)',
        (tester) async {
      Future<String?> renderInitials(String fullName) async {
        final user = PassengerAccount(
          id: 'u1',
          tenantId: 'rotaflow',
          fullName: fullName,
          cpf: '52998224725',
          email: 'user@example.test',
          phone: '22999990000',
          consentAt: DateTime(2026),
        );
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('avatar_scope_$fullName'),
            overrides: [
              authSessionProvider.overrideWithBuild((_, _) => user),
              avatarPathProvider.overrideWithBuild((_, _) => null),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const Scaffold(
                body: Center(child: UserAvatarWidget(size: 48)),
              ),
            ),
          ),
        );
        final texts = tester.widgetList<Text>(find.byType(Text)).toList();
        return texts.isEmpty ? null : texts.first.data;
      }

      expect(await renderInitials('María José de la Cruz y Fernández'), 'MF');
      expect(
        await renderInitials('Christopher Alexander Montgomery III'),
        'CI',
      );
      expect(await renderInitials('  Sam   Lee '), 'SL');
      expect(await renderInitials('🦊 Fox'), '🦊F');
    });
  });
}
