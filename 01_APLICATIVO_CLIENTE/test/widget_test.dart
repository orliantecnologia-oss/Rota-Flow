import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rotaflow_app/app.dart';
import 'package:rotaflow_app/core/exports.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  testWidgets('RotaFlowApp inicializa sem erros no boot', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PrefsKeys.onboardingSeen: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPrefsProvider.overrideWithValue(LocalPrefsService(prefs)),
        ],
        child: const RotaFlowApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);

    // Avança o timer de abertura da Splash (1400ms) para evitar timer pendente no teardown
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 300));
  });
}
