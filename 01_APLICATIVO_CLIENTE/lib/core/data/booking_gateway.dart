import '../domain/booking_models.dart';
import '../env/app_config.dart';
import '../network/result.dart';
import '../theme/app_tokens.dart';
import '../utils/money_formatter.dart';
import 'local_booking_engine.dart';

/// Contrato unificado da camada de dados (suporta motor local e adaptador Supabase).
abstract interface class BookingGateway {
  TenantThemeConfig getTenantConfig();
  List<PromoBanner> getPromoBanners();
  List<PopularDestination> getPopularDestinations();
  Future<Result<List<String>>> getCities();
  Future<Result<List<TripSummary>>> searchTrips({
    required String originCity,
    required String destinationCity,
    required String travelDateKey,
    required int passengersCount,
  });
  Future<Result<TripDetails>> getTripDetails(String tripId);
  Future<Result<List<TripSeat>>> getSeatMap(String tripId, String? userId);
  Future<Result<({List<String> holdIds, DateTime expiresAt})>> holdSeats({
    required String tripId,
    required List<String> seatIds,
    required String userId,
  });
  Future<void> releaseHold(String tripId, String userId);
  Future<CouponValidationResult> validateCoupon(String code, int subtotalCents);
  Future<Result<ReservationRecord>> createReservation({
    required String tripId,
    required List<String> holdIds,
    required List<PassengerTicketInput> passengers,
    String? couponCode,
    required String idempotencyKey,
    required String userId,
  });
  Future<Result<PixPaymentRecord>> createPixPayment({
    required String reservationId,
    required String userId,
  });
  Future<Result<PixConfirmationResult>> confirmPixPayment({
    required String reservationId,
    required int amountCents,
  });
  Future<Result<List<TicketRecord>>> listMyTickets();
  Future<Result<TicketRecord>> getTicket(String ticketId);
  Future<Result<CancellationQuote>> getCancellationQuote(String ticketId);
  Future<Result<({TicketRecord ticket, int refundCents, int retentionCents})>>
      requestCancellation({
    required String ticketId,
    required String userId,
  });
  Future<Result<PassengerAccount>> signIn(String identifier);
  Future<Result<PassengerAccount>> registerUser({
    required String fullName,
    required String cpf,
    required String email,
    required String phone,
  });
  PassengerAccount get defaultUser;
  List<AppNotificationItem> listNotifications();
}

/// Implementação resiliente que utiliza o motor local quando não há instância Supabase ativa
/// e encapsula falhas em [Result] sem vazar exceções técnicas para a interface.
class RotaFlowBookingGateway implements BookingGateway {
  RotaFlowBookingGateway({
    required this.config,
    LocalBookingEngine? localEngine,
  }) : _engine = localEngine ?? LocalBookingEngine();

  final AppConfig config;
  final LocalBookingEngine _engine;

  /// Reservado para quando `APP_ENV` apontar para instância Supabase remota ativa.
  bool get usesRemoteBackend => config.hasSupabaseConfig;

  @override
  PassengerAccount get defaultUser => _engine.defaultUser;

  @override
  TenantThemeConfig getTenantConfig() => _engine.tenantConfig;

  @override
  List<PromoBanner> getPromoBanners() => _engine.promoBanners;

  @override
  List<PopularDestination> getPopularDestinations() => _engine.popularDestinations;

  @override
  List<AppNotificationItem> listNotifications() => _engine.listNotifications();

  @override
  Future<Result<List<String>>> getCities() async {
    return Success(_engine.getCities());
  }

  @override
  Future<Result<List<TripSummary>>> searchTrips({
    required String originCity,
    required String destinationCity,
    required String travelDateKey,
    required int passengersCount,
  }) async {
    try {
      final trips = _engine.searchTrips(
        originCity: originCity,
        destinationCity: destinationCity,
        travelDateKey: travelDateKey,
        passengersCount: passengersCount,
      );
      return Success(trips);
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Não foi possível carregar as viagens disponíveis.'),
      );
    }
  }

  @override
  Future<Result<TripDetails>> getTripDetails(String tripId) async {
    final trip = _engine.getTripDetails(tripId);
    if (trip == null) {
      return const FailureResult(
        AppFailure(message: 'Viagem não encontrada.', code: 'not_found'),
      );
    }
    return Success(trip);
  }

  @override
  Future<Result<List<TripSeat>>> getSeatMap(String tripId, String? userId) async {
    return Success(_engine.getSeatMap(tripId, userId));
  }

  @override
  Future<Result<({List<String> holdIds, DateTime expiresAt})>> holdSeats({
    required String tripId,
    required List<String> seatIds,
    required String userId,
  }) async {
    try {
      return Success(
        _engine.holdSeats(tripId: tripId, seatIds: seatIds, userId: userId),
      );
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Poltrona indisponível no momento. Atualize o mapa.'),
      );
    }
  }

  @override
  Future<void> releaseHold(String tripId, String userId) async {
    _engine.releaseHold(tripId, userId);
  }

  @override
  Future<CouponValidationResult> validateCoupon(
    String code,
    int subtotalCents,
  ) async {
    return _engine.validateCoupon(code, subtotalCents);
  }

  @override
  Future<Result<ReservationRecord>> createReservation({
    required String tripId,
    required List<String> holdIds,
    required List<PassengerTicketInput> passengers,
    String? couponCode,
    required String idempotencyKey,
    required String userId,
  }) async {
    try {
      return Success(
        _engine.createReservation(
          tripId: tripId,
          holdIds: holdIds,
          passengers: passengers,
          couponCode: couponCode,
          idempotencyKey: idempotencyKey,
          userId: userId,
        ),
      );
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Não foi possível criar sua reserva.'),
      );
    }
  }

  @override
  Future<Result<PixPaymentRecord>> createPixPayment({
    required String reservationId,
    required String userId,
  }) async {
    try {
      return Success(
        _engine.createPixPayment(reservationId: reservationId, userId: userId),
      );
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Não foi possível gerar o código Pix.'),
      );
    }
  }

  @override
  Future<Result<PixConfirmationResult>> confirmPixPayment({
    required String reservationId,
    required int amountCents,
  }) async {
    try {
      final eventId =
          'evt_${reservationId}_${DateTime.now().millisecondsSinceEpoch}';
      return Success(
        _engine.processPixConfirmation(
          eventId: eventId,
          reservationId: reservationId,
          amountCents: amountCents,
        ),
      );
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Não foi possível confirmar o pagamento agora.'),
      );
    }
  }

  @override
  Future<Result<List<TicketRecord>>> listMyTickets() async {
    return Success(_engine.listMyTickets());
  }

  @override
  Future<Result<TicketRecord>> getTicket(String ticketId) async {
    final ticket = _engine.getTicket(ticketId);
    if (ticket == null) {
      return const FailureResult(
        AppFailure(message: 'Passagem não encontrada.', code: 'not_found'),
      );
    }
    return Success(ticket);
  }

  @override
  Future<Result<CancellationQuote>> getCancellationQuote(String ticketId) async {
    try {
      return Success(_engine.getCancellationQuote(ticketId));
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Não foi possível calcular as condições.'),
      );
    }
  }

  @override
  Future<Result<({TicketRecord ticket, int refundCents, int retentionCents})>>
      requestCancellation({
    required String ticketId,
    required String userId,
  }) async {
    try {
      return Success(
        _engine.requestCancellation(ticketId: ticketId, userId: userId),
      );
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Não foi possível concluir o cancelamento.'),
      );
    }
  }

  @override
  Future<Result<PassengerAccount>> signIn(String identifier) async {
    return Success(_engine.signIn(identifier: identifier));
  }

  @override
  Future<Result<PassengerAccount>> registerUser({
    required String fullName,
    required String cpf,
    required String email,
    required String phone,
  }) async {
    try {
      return Success(
        _engine.registerUser(
          fullName: fullName,
          cpf: cpf,
          email: email,
          phone: phone,
        ),
      );
    } on AppFailure catch (e) {
      return FailureResult(e);
    } catch (_) {
      return const FailureResult(
        AppFailure(message: 'Não foi possível concluir o cadastro.'),
      );
    }
  }
}
