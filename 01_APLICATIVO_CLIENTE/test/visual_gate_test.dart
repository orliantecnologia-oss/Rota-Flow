import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rotaflow_app/core/exports.dart';
import 'package:rotaflow_app/features/auth/exports.dart';
import 'package:rotaflow_app/features/checkout/exports.dart';
import 'package:rotaflow_app/features/help/exports.dart';
import 'package:rotaflow_app/features/profile/exports.dart';
import 'package:rotaflow_app/features/search/exports.dart';
import 'package:rotaflow_app/features/seats/exports.dart';
import 'package:rotaflow_app/features/tickets/exports.dart';
import 'package:rotaflow_app/features/trip/exports.dart';
import 'package:rotaflow_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SeededCheckoutController extends CheckoutSessionController {
  _SeededCheckoutController(this._seed);
  final CheckoutSessionState _seed;

  @override
  CheckoutSessionState build() => _seed;
}

Widget _wrapForGate({
  required Widget child,
  required LocalPrefsService prefs,
  ThemeMode mode = ThemeMode.light,
  double textScale = 1.0,
  CheckoutSessionState? seededCheckout,
}) {
  return ProviderScope(
    overrides: [
      localPrefsProvider.overrideWithValue(prefs),
      if (seededCheckout != null)
        checkoutSessionProvider.overrideWith(
          () => _SeededCheckoutController(seededCheckout),
        ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: mode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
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
      builder: (context, inner) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(textScale)),
          child: inner ?? const SizedBox.shrink(),
        );
      },
      home: child,
    ),
  );
}

Future<void> _pumpAndVerifyA11y(
  WidgetTester tester, {
  required Widget widget,
  required Size size,
  String? goldenName,
  bool checkContrast = true,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final semantics = tester.ensureSemantics();
  try {
    await tester.pumpWidget(widget);
    // Bomba finita para acomodar futuros e animações iniciais sem travar em carrosséis contínuos
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    expect(tester.takeException(), isNull);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    if (checkContrast) {
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    if (goldenName != null) {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$goldenName'),
      );
    }
  } finally {
    semantics.dispose();
  }
}

void main() {
  late LocalPrefsService prefs;
  late String sampleTripId;
  late String sampleTicketId;
  late String tomorrowKey;
  late CheckoutSessionState seededCheckout;

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    SharedPreferences.setMockInitialValues(<String, Object>{
      PrefsKeys.onboardingSeen: true,
    });
    final sp = await SharedPreferences.getInstance();
    prefs = LocalPrefsService(sp);

    final engine = LocalBookingEngine();
    tomorrowKey = getSaoPauloDateKey(
      DateTime.now().toUtc().add(const Duration(days: 1)),
    );
    final trips = engine.searchTrips(
      originCity: 'Itaperuna',
      destinationCity: 'Rio de Janeiro',
      travelDateKey: tomorrowKey,
      passengersCount: 1,
    );
    sampleTripId = trips.first.id;
    final sampleTicket = engine.listMyTickets().first;
    sampleTicketId = sampleTicket.id;

    final tripDetails = engine.getTripDetails(sampleTripId)!;
    final availableSeat = engine
        .getSeatMap(sampleTripId, engine.defaultUser.id)
        .firstWhere((s) => s.status == SeatStatus.available);
    final hold = engine.holdSeats(
      tripId: sampleTripId,
      seatIds: [availableSeat.id],
      userId: engine.defaultUser.id,
    );
    final passengers = [
      PassengerTicketInput(
        tripSeatId: availableSeat.id,
        seatLabel: availableSeat.label,
        fullName: engine.defaultUser.fullName,
        cpf: engine.defaultUser.cpf,
        boardingStopId: tripDetails.stops.first.id,
        alightingStopId: tripDetails.stops.last.id,
      ),
    ];
    final reservation = engine.createReservation(
      tripId: sampleTripId,
      holdIds: hold.holdIds,
      passengers: passengers,
      couponCode: 'ROTA10',
      idempotencyKey: 'gate-seed-idem',
      userId: engine.defaultUser.id,
    );
    final pix = engine.createPixPayment(
      reservationId: reservation.id,
      userId: engine.defaultUser.id,
    );

    seededCheckout = CheckoutSessionState(
      trip: tripDetails,
      selectedSeats: [availableSeat],
      holdIds: hold.holdIds,
      holdExpiresAt: hold.expiresAt,
      desiredPassengersCount: 1,
      passengers: passengers,
      idempotencyKey: 'gate-seed-idem',
      couponCode: 'ROTA10',
      discountCents: reservation.discountCents,
      acceptedRules: true,
      reservation: reservation,
      pixPayment: pix,
      confirmedTickets: [sampleTicket],
    );
  });

  group('Visual & Accessibility Gate (Light / Dark / 1.35x / Compacto)', () {
    testWidgets('HomeScreen Light 390x844 sem overflow + A11y + Golden', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'home_light.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: const HomeScreen(),
        ),
      );
    });

    testWidgets('HomeScreen Dark 390x844 sem overflow + A11y + Golden', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'home_dark.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.dark,
          child: const HomeScreen(),
        ),
      );
    });

    testWidgets('HomeScreen Compacto 320x620 com TextScaler 1.35x sem overflow', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(320, 620),
        goldenName: 'home_compact_135.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          textScale: 1.35,
          child: const HomeScreen(),
        ),
      );
    });

    testWidgets('ResultsScreen Light 390x844 sem overflow + A11y + Golden', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'results_light.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: ResultsScreen(
            originCity: 'Itaperuna',
            destinationCity: 'Rio de Janeiro',
            travelDateKey: tomorrowKey,
            passengersCount: 1,
          ),
        ),
      );
    });

    testWidgets('SeatMapScreen Light 390x844 sem overflow + A11y + Golden', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'seat_map_light.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: SeatMapScreen(
            tripId: sampleTripId,
            passengersCount: 1,
          ),
        ),
      );
    });

    testWidgets('TicketScreen Light 390x844 sem overflow + A11y + Golden', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'ticket_light.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: TicketScreen(ticketId: sampleTicketId),
        ),
      );
    });

    testWidgets('ProfileScreen Dark 390x844 com TextScaler 1.35x sem overflow + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'profile_dark_135.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.dark,
          textScale: 1.35,
          child: const ProfileScreen(),
        ),
      );
    });

    testWidgets('TripDetailsScreen Light 390x844 sem overflow + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: TripDetailsScreen(tripId: sampleTripId, passengersCount: 1),
        ),
      );
    });

    testWidgets('MyTripsScreen Light 390x844 sem overflow + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'my_trips_light.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: const MyTripsScreen(),
        ),
      );
    });

    testWidgets('HelpCenterScreen Dark 390x844 com TextScaler 1.35x sem overflow + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        goldenName: 'help_dark_135.png',
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.dark,
          textScale: 1.35,
          child: const HelpCenterScreen(),
        ),
      );
    });

    testWidgets('CancellationScreen Light 390x844 sem overflow + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: CancellationScreen(ticketId: sampleTicketId),
        ),
      );
    });

    testWidgets('LoginScreen Light 390x844 sem overflow + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          child: const LoginScreen(),
        ),
      );
    });

    testWidgets('SeatMapScreen Dark 390x844 @ 1.35x e Compacto 320x620 + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.dark,
          textScale: 1.35,
          child: SeatMapScreen(
            tripId: sampleTripId,
            passengersCount: 1,
          ),
        ),
      );

      await _pumpAndVerifyA11y(
        tester,
        size: const Size(320, 620),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          textScale: 1.35,
          child: SeatMapScreen(
            tripId: sampleTripId,
            passengersCount: 1,
          ),
        ),
      );
    });

    testWidgets('PassengersScreen Light 390x844 com sessão ativa + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          seededCheckout: seededCheckout,
          child: const PassengersScreen(),
        ),
      );
    });

    testWidgets('SummaryScreen Dark 390x844 @ 1.35x com cupom ativo + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.dark,
          textScale: 1.35,
          seededCheckout: seededCheckout,
          child: const SummaryScreen(),
        ),
      );
    });

    testWidgets('PixPaymentScreen Light 390x844 + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.light,
          seededCheckout: seededCheckout,
          child: PixPaymentScreen(
            reservationId: seededCheckout.reservation!.id,
          ),
        ),
      );
    });

    testWidgets('ConfirmationScreen Dark 390x844 + A11y', (tester) async {
      await _pumpAndVerifyA11y(
        tester,
        size: const Size(390, 844),
        widget: _wrapForGate(
          prefs: prefs,
          mode: ThemeMode.dark,
          seededCheckout: seededCheckout,
          child: const ConfirmationScreen(),
        ),
      );
    });
  });
}
