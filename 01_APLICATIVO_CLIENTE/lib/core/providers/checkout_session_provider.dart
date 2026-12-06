import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/local_booking_engine.dart';
import '../domain/booking_models.dart';

/// Estado imutável compartilhado ao longo das 4 etapas do fluxo de compra.
@immutable
class CheckoutSessionState {
  const CheckoutSessionState({
    this.trip,
    this.selectedSeats = const [],
    this.holdIds = const [],
    this.holdExpiresAt,
    this.desiredPassengersCount = 1,
    this.passengers = const [],
    this.idempotencyKey = '',
    this.couponCode,
    this.discountCents = 0,
    this.acceptedRules = false,
    this.reservation,
    this.pixPayment,
    this.confirmedTickets = const [],
  });

  final TripDetails? trip;
  final List<TripSeat> selectedSeats;
  final List<String> holdIds;
  final DateTime? holdExpiresAt;
  final int desiredPassengersCount;
  final List<PassengerTicketInput> passengers;
  final String idempotencyKey;
  final String? couponCode;
  final int discountCents;
  final bool acceptedRules;
  final ReservationRecord? reservation;
  final PixPaymentRecord? pixPayment;
  final List<TicketRecord> confirmedTickets;

  int get subtotalCents =>
      (trip?.basePriceCents ?? 0) * selectedSeats.length;

  int get convenienceFeeCents =>
      LocalBookingEngine.convenienceFeeCents * selectedSeats.length;

  int get totalCents =>
      (subtotalCents + convenienceFeeCents - discountCents)
          .clamp(0, subtotalCents + convenienceFeeCents);

  bool get hasActiveSeatHold =>
      trip != null &&
      selectedSeats.isNotEmpty &&
      holdIds.length == selectedSeats.length;

  CheckoutSessionState copyWith({
    TripDetails? trip,
    List<TripSeat>? selectedSeats,
    List<String>? holdIds,
    DateTime? holdExpiresAt,
    int? desiredPassengersCount,
    List<PassengerTicketInput>? passengers,
    String? idempotencyKey,
    String? couponCode,
    bool clearCoupon = false,
    int? discountCents,
    bool? acceptedRules,
    ReservationRecord? reservation,
    bool clearReservation = false,
    PixPaymentRecord? pixPayment,
    bool clearPixPayment = false,
    List<TicketRecord>? confirmedTickets,
  }) {
    return CheckoutSessionState(
      trip: trip ?? this.trip,
      selectedSeats: selectedSeats ?? this.selectedSeats,
      holdIds: holdIds ?? this.holdIds,
      holdExpiresAt: holdExpiresAt ?? this.holdExpiresAt,
      desiredPassengersCount:
          desiredPassengersCount ?? this.desiredPassengersCount,
      passengers: passengers ?? this.passengers,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      couponCode: clearCoupon ? null : (couponCode ?? this.couponCode),
      discountCents: discountCents ?? this.discountCents,
      acceptedRules: acceptedRules ?? this.acceptedRules,
      reservation: clearReservation ? null : (reservation ?? this.reservation),
      pixPayment: clearPixPayment ? null : (pixPayment ?? this.pixPayment),
      confirmedTickets: confirmedTickets ?? this.confirmedTickets,
    );
  }
}

/// Controlador de sessão do checkout (poltronas → passageiros → resumo → Pix).
class CheckoutSessionController extends Notifier<CheckoutSessionState> {
  static const Uuid _uuid = Uuid();

  @override
  CheckoutSessionState build() => const CheckoutSessionState();

  /// Inicia uma nova tentativa de compra a partir das poltronas bloqueadas no mapa.
  void startFromSeatHold({
    required TripDetails trip,
    required List<TripSeat> selectedSeats,
    required List<String> holdIds,
    required DateTime expiresAt,
    required int desiredCount,
    PassengerAccount? buyer,
  }) {
    final boardingStop = trip.stops.firstWhere(
      (s) => s.allowsBoarding,
      orElse: () => trip.stops.first,
    );
    final alightingStop = trip.stops.lastWhere(
      (s) => s.allowsAlighting,
      orElse: () => trip.stops.last,
    );

    final initialPassengers = List<PassengerTicketInput>.generate(
      selectedSeats.length,
      (index) {
        final seat = selectedSeats[index];
        final useBuyer = index == 0 && buyer != null;
        return PassengerTicketInput(
          tripSeatId: seat.id,
          seatLabel: seat.label,
          fullName: useBuyer ? buyer.fullName : '',
          cpf: useBuyer ? buyer.cpf : '',
          boardingStopId: boardingStop.id,
          alightingStopId: alightingStop.id,
        );
      },
    );

    state = CheckoutSessionState(
      trip: trip,
      selectedSeats: selectedSeats,
      holdIds: holdIds,
      holdExpiresAt: expiresAt,
      desiredPassengersCount: desiredCount,
      passengers: initialPassengers,
      idempotencyKey: _uuid.v4(),
    );
  }

  /// Atualiza os passageiros nominais e renova a chave de idempotência se necessário.
  void setPassengers(List<PassengerTicketInput> passengers) {
    state = state.copyWith(
      passengers: passengers,
      clearReservation: true,
      clearPixPayment: true,
    );
  }

  /// Aplica ou remove cupom promocional e gera nova tentativa idempotente se reserva mudou.
  void setCoupon({String? code, required int discountCents}) {
    state = state.copyWith(
      couponCode: code,
      clearCoupon: code == null,
      discountCents: discountCents,
      idempotencyKey: _uuid.v4(),
      clearReservation: true,
      clearPixPayment: true,
    );
  }

  /// Marca aceite das regras de embarque e cancelamento.
  void setAcceptedRules(bool value) {
    state = state.copyWith(acceptedRules: value);
  }

  /// Registra a reserva criada e o código Pix ativo para liquidação.
  void setReservationAndPix({
    required ReservationRecord reservation,
    required PixPaymentRecord pixPayment,
  }) {
    state = state.copyWith(
      reservation: reservation,
      pixPayment: pixPayment,
    );
  }

  /// Salva os bilhetes confirmados após compensação do Pix.
  void setConfirmedTickets(List<TicketRecord> tickets) {
    state = state.copyWith(confirmedTickets: tickets);
  }

  /// Limpa os dados da compra em andamento.
  void reset() {
    state = const CheckoutSessionState();
  }
}

final checkoutSessionProvider =
    NotifierProvider<CheckoutSessionController, CheckoutSessionState>(
  CheckoutSessionController.new,
);
