import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:rotaflow_app/core/data/local_booking_engine.dart';
import 'package:rotaflow_app/core/domain/booking_models.dart';
import 'package:rotaflow_app/core/network/result.dart';
import 'package:rotaflow_app/core/utils/cpf_validator.dart';
import 'package:rotaflow_app/core/utils/date_sp_formatter.dart';
import 'package:rotaflow_app/core/utils/money_formatter.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  group('Dinheiro e Política de Cancelamento', () {
    test('assertIntegerCents aceita inteiros >= 0 e rejeita negativos', () {
      expect(assertIntegerCents(0), 0);
      expect(assertIntegerCents(8990), 8990);
      expect(() => assertIntegerCents(-1), throwsRangeError);
    });

    test('calculatePercentDiscountCents calcula desconto inteiro sem ponto flutuante', () {
      expect(calculatePercentDiscountCents(10000, 10), 1000);
      expect(calculatePercentDiscountCents(8990, 10), 899);
      expect(calculatePercentDiscountCents(8990, 0), 0);
      expect(calculatePercentDiscountCents(8990, 100), 8990);
    });

    test('política de cancelamento aplica 100% >=24h, retenção 20% entre 2h-24h e bloqueia <2h', () {
      const policy = LocalBookingEngine.cancellationPolicy;

      final freeQuote = calculateCancellationRefundCents(
        paidCents: 10000,
        hoursUntilDeparture: 26.0,
        policy: policy,
      );
      expect(freeQuote.allowed, isTrue);
      expect(freeQuote.retentionCents, 0);
      expect(freeQuote.refundCents, 10000);

      final retainedQuote = calculateCancellationRefundCents(
        paidCents: 10000,
        hoursUntilDeparture: 12.0,
        policy: policy,
      );
      expect(retainedQuote.allowed, isTrue);
      expect(retainedQuote.retentionCents, 2000);
      expect(retainedQuote.refundCents, 8000);

      final blockedQuote = calculateCancellationRefundCents(
        paidCents: 10000,
        hoursUntilDeparture: 1.5,
        policy: policy,
      );
      expect(blockedQuote.allowed, isFalse);
      expect(blockedQuote.refundCents, 0);
      expect(blockedQuote.reason, isNotNull);
    });
  });

  group('CPF e Fuso Horário America/Sao_Paulo', () {
    test('isValidCpf valida dígitos verificadores reais e rejeita sequências', () {
      expect(isValidCpf('52998224725'), isTrue);
      expect(isValidCpf('529.982.247-25'), isTrue);
      expect(isValidCpf('111.111.111-11'), isFalse);
      expect(isValidCpf('123.456.789-00'), isFalse);
      expect(maskCpf('52998224725'), '***.982.247-**');
    });

    test('conversão UTC <-> America/Sao_Paulo mantém virada de dia correta', () {
      // 23:15 em Brasília no dia 10 = 02:15 UTC do dia 11
      final utc = fromSaoPauloWallTimeToUtc(2026, 12, 10, 23, 15);
      expect(getSaoPauloDateKey(utc), '2026-12-10');
      expect(formatTimeSp(utc), '23:15');
      expect(formatDateSp(utc), '10/12/2026');
    });
  });

  group('Motor Transacional de Reservas (Concorrência, Expiração e Idempotência)', () {
    test('50 solicitações concorrentes para a mesma poltrona resultam em exatamente 1 sucesso', () async {
      var now = DateTime.utc(2026, 12, 10, 12, 0);
      final engine = LocalBookingEngine(clock: () => now);
      final tomorrowKey = getSaoPauloDateKey(now.add(const Duration(days: 1)));

      final trips = engine.searchTrips(
        originCity: 'Itaperuna',
        destinationCity: 'Rio de Janeiro',
        travelDateKey: tomorrowKey,
        passengersCount: 1,
        nowOverride: now,
      );
      expect(trips, isNotEmpty);
      final trip = trips.first;
      final availableSeat = engine
          .getSeatMap(trip.id, null, nowOverride: now)
          .firstWhere((s) => s.status == SeatStatus.available);

      var successes = 0;
      var conflicts = 0;

      await Future.wait(
        List.generate(50, (i) async {
          try {
            engine.holdSeats(
              tripId: trip.id,
              seatIds: [availableSeat.id],
              userId: 'user-race-$i',
              nowOverride: now,
            );
            successes++;
          } on AppFailure catch (e) {
            if (e.code == 'seat_conflict') {
              conflicts++;
            } else {
              rethrow;
            }
          }
        }),
      );

      expect(successes, 1);
      expect(conflicts, 49);
    });

    test('hold expira após 10 minutos e libera a poltrona para outro usuário', () {
      var now = DateTime.utc(2026, 12, 10, 12, 0);
      final engine = LocalBookingEngine(clock: () => now);
      final tomorrowKey = getSaoPauloDateKey(now.add(const Duration(days: 1)));
      final trip = engine
          .searchTrips(
            originCity: 'Itaperuna',
            destinationCity: 'Rio de Janeiro',
            travelDateKey: tomorrowKey,
            passengersCount: 1,
            nowOverride: now,
          )
          .first;
      final seat = engine
          .getSeatMap(trip.id, null, nowOverride: now)
          .firstWhere((s) => s.status == SeatStatus.available);

      engine.holdSeats(
        tripId: trip.id,
        seatIds: [seat.id],
        userId: 'buyer-a',
        nowOverride: now,
      );

      // 5 minutos depois ainda pertence ao comprador A
      now = now.add(const Duration(minutes: 5));
      expect(
        () => engine.holdSeats(
          tripId: trip.id,
          seatIds: [seat.id],
          userId: 'buyer-b',
          nowOverride: now,
        ),
        throwsA(isA<AppFailure>()),
      );

      // 11 minutos depois expirou e comprador B consegue reservar
      now = now.add(const Duration(minutes: 6));
      final bHold = engine.holdSeats(
        tripId: trip.id,
        seatIds: [seat.id],
        userId: 'buyer-b',
        nowOverride: now,
      );
      expect(bHold.holdIds, hasLength(1));
    });

    test('reserva idempotente, confirmação Pix idempotente e cancelamento liberando poltrona', () {
      final now = DateTime.utc(2026, 12, 10, 12, 0);
      final engine = LocalBookingEngine(clock: () => now);
      final tomorrowKey = getSaoPauloDateKey(now.add(const Duration(days: 1)));
      final tripSummary = engine
          .searchTrips(
            originCity: 'Itaperuna',
            destinationCity: 'Rio de Janeiro',
            travelDateKey: tomorrowKey,
            passengersCount: 1,
            nowOverride: now,
          )
          .first;
      final trip = engine.getTripDetails(tripSummary.id, nowOverride: now)!;
      final seat = engine
          .getSeatMap(trip.id, null, nowOverride: now)
          .firstWhere((s) => s.status == SeatStatus.available);

      final hold = engine.holdSeats(
        tripId: trip.id,
        seatIds: [seat.id],
        userId: engine.defaultUser.id,
        nowOverride: now,
      );

      final passengers = [
        PassengerTicketInput(
          tripSeatId: seat.id,
          seatLabel: seat.label,
          fullName: 'Rodrigo Almeida',
          cpf: '52998224725',
          boardingStopId: trip.stops.first.id,
          alightingStopId: trip.stops.last.id,
        ),
      ];

      final r1 = engine.createReservation(
        tripId: trip.id,
        holdIds: hold.holdIds,
        passengers: passengers,
        couponCode: 'ROTA10',
        idempotencyKey: 'idem-123',
        userId: engine.defaultUser.id,
        nowOverride: now,
      );
      final r2 = engine.createReservation(
        tripId: trip.id,
        holdIds: hold.holdIds,
        passengers: passengers,
        couponCode: 'ROTA10',
        idempotencyKey: 'idem-123',
        userId: engine.defaultUser.id,
        nowOverride: now,
      );
      expect(r1.id, r2.id);
      expect(r1.discountCents, calculatePercentDiscountCents(trip.basePriceCents, 10));

      final pix = engine.createPixPayment(
        reservationId: r1.id,
        userId: engine.defaultUser.id,
        nowOverride: now,
      );

      final c1 = engine.processPixConfirmation(
        eventId: 'evt-unique-1',
        reservationId: r1.id,
        amountCents: pix.amountCents,
        nowOverride: now,
      );
      expect(c1.outcome, PixConfirmationOutcome.confirmed);
      expect(c1.tickets, hasLength(1));

      final c2 = engine.processPixConfirmation(
        eventId: 'evt-unique-1',
        reservationId: r1.id,
        amountCents: pix.amountCents,
        nowOverride: now,
      );
      expect(c2.outcome, PixConfirmationOutcome.duplicateIgnored);
      expect(c2.tickets.single.id, c1.tickets.single.id);

      // Cancelamento deve liberar a poltrona para o catálogo
      final cancelResult = engine.requestCancellation(
        ticketId: c1.tickets.single.id,
        userId: engine.defaultUser.id,
        nowOverride: now,
      );
      expect(cancelResult.ticket.status, TicketStatus.cancelled);

      final updatedSeat = engine
          .getSeatMap(trip.id, null, nowOverride: now)
          .firstWhere((s) => s.id == seat.id);
      expect(updatedSeat.status, SeatStatus.available);
    });

    test('pagamento tardio em assento já vendido retorna needsResolution', () {
      var now = DateTime.utc(2026, 12, 10, 12, 0);
      final engine = LocalBookingEngine(clock: () => now);
      final tomorrowKey = getSaoPauloDateKey(now.add(const Duration(days: 1)));
      final trip = engine.getTripDetails(
        engine
            .searchTrips(
              originCity: 'Itaperuna',
              destinationCity: 'Rio de Janeiro',
              travelDateKey: tomorrowKey,
              passengersCount: 1,
              nowOverride: now,
            )
            .first
            .id,
        nowOverride: now,
      )!;
      final seat = engine
          .getSeatMap(trip.id, null, nowOverride: now)
          .firstWhere((s) => s.status == SeatStatus.available);

      // Usuário A inicia reserva e gera Pix
      final holdA = engine.holdSeats(
        tripId: trip.id,
        seatIds: [seat.id],
        userId: 'user-a',
        nowOverride: now,
      );
      final resA = engine.createReservation(
        tripId: trip.id,
        holdIds: holdA.holdIds,
        passengers: [
          PassengerTicketInput(
            tripSeatId: seat.id,
            seatLabel: seat.label,
            fullName: 'Maria Silva',
            cpf: '52998224725',
            boardingStopId: trip.stops.first.id,
            alightingStopId: trip.stops.last.id,
          ),
        ],
        idempotencyKey: 'idem-a',
        userId: 'user-a',
        nowOverride: now,
      );
      final pixA = engine.createPixPayment(
        reservationId: resA.id,
        userId: 'user-a',
        nowOverride: now,
      );

      // Passam 12 minutos: hold de A expira, usuário B compra e liquida antes
      now = now.add(const Duration(minutes: 12));
      final holdB = engine.holdSeats(
        tripId: trip.id,
        seatIds: [seat.id],
        userId: 'user-b',
        nowOverride: now,
      );
      final resB = engine.createReservation(
        tripId: trip.id,
        holdIds: holdB.holdIds,
        passengers: [
          PassengerTicketInput(
            tripSeatId: seat.id,
            seatLabel: seat.label,
            fullName: 'João Souza',
            cpf: '52998224725',
            boardingStopId: trip.stops.first.id,
            alightingStopId: trip.stops.last.id,
          ),
        ],
        idempotencyKey: 'idem-b',
        userId: 'user-b',
        nowOverride: now,
      );
      final pixB = engine.createPixPayment(
        reservationId: resB.id,
        userId: 'user-b',
        nowOverride: now,
      );
      engine.processPixConfirmation(
        eventId: 'evt-b',
        reservationId: resB.id,
        amountCents: pixB.amountCents,
        nowOverride: now,
      );

      // Confirmação tardia de A detecta conflito sem duplicar assento
      final lateA = engine.processPixConfirmation(
        eventId: 'evt-a-late',
        reservationId: resA.id,
        amountCents: pixA.amountCents,
        nowOverride: now,
      );
      expect(lateA.outcome, PixConfirmationOutcome.needsResolution);
      expect(lateA.tickets, isEmpty);
      expect(
        engine.getReservation(resA.id)?.status,
        ReservationStatus.needsResolution,
      );
    });
  });
}
