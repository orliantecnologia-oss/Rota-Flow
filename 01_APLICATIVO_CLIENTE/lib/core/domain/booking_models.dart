import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking_models.freezed.dart';
part 'booking_models.g.dart';

/// Tipos de veículo operados na malha rodoviária.
enum VehicleType {
  van,
  micro,
  bus,
}

/// Estado do ciclo de vida de uma viagem publicada.
enum TripStatus {
  draft,
  published,
  salesSuspended,
  cancelled,
  completed,
}

/// Estado atual de uma poltrona no mapa do veículo.
enum SeatStatus {
  available,
  held,
  sold,
  blocked,
}

/// Estado transacional da reserva no servidor.
enum ReservationStatus {
  started,
  awaitingPayment,
  confirmed,
  expired,
  cancelled,
  refunded,
  completed,
  needsResolution,
}

/// Situação do bilhete digital emitido para embarque.
enum TicketStatus {
  valid,
  used,
  cancelled,
}

/// Situação da cobrança Pix vinculada à reserva.
enum PixPaymentStatus {
  pending,
  paid,
  expired,
  refunded,
}

/// Perfil do passageiro autenticado.
@freezed
abstract class PassengerAccount with _$PassengerAccount {
  const factory PassengerAccount({
    required String id,
    required String tenantId,
    required String fullName,
    required String cpf,
    required String email,
    required String phone,
    String? birthDate,
    required DateTime consentAt,
  }) = _PassengerAccount;

  factory PassengerAccount.fromJson(Map<String, dynamic> json) =>
      _$PassengerAccountFromJson(json);
}

/// Ponto de parada com horários e permissões de embarque/desembarque.
@freezed
abstract class TripStop with _$TripStop {
  const factory TripStop({
    required String id,
    required String stopName,
    required String city,
    required String state,
    required String address,
    String? instructions,
    required int position,
    required DateTime scheduledAt,
    required bool allowsBoarding,
    required bool allowsAlighting,
  }) = _TripStop;

  factory TripStop.fromJson(Map<String, dynamic> json) =>
      _$TripStopFromJson(json);
}

/// Resumo de viagem exibido nos resultados de busca.
@freezed
abstract class TripSummary with _$TripSummary {
  const factory TripSummary({
    required String id,
    required String tenantId,
    required String routeName,
    required String originCity,
    required String originState,
    required String destinationCity,
    required String destinationState,
    required DateTime departsAt,
    required DateTime arrivesAt,
    required int durationMinutes,
    required VehicleType vehicleType,
    required String categoryLabel,
    required String vehicleModel,
    required List<String> amenities,
    required String baggageAllowance,
    required int basePriceCents,
    required int availableSeatsCount,
    required int totalSeatsCount,
    required TripStatus status,
    @Default(false) bool isBestOption,
  }) = _TripSummary;

  factory TripSummary.fromJson(Map<String, dynamic> json) =>
      _$TripSummaryFromJson(json);
}

/// Detalhes completos da viagem incluindo paradas e regras de embarque.
@freezed
abstract class TripDetails with _$TripDetails {
  const factory TripDetails({
    required String id,
    required String tenantId,
    required String routeName,
    required String originCity,
    required String originState,
    required String destinationCity,
    required String destinationState,
    required DateTime departsAt,
    required DateTime arrivesAt,
    required int durationMinutes,
    required VehicleType vehicleType,
    required String categoryLabel,
    required String vehicleModel,
    required List<String> amenities,
    required String baggageAllowance,
    required int basePriceCents,
    required int availableSeatsCount,
    required int totalSeatsCount,
    required TripStatus status,
    @Default(false) bool isBestOption,
    required List<TripStop> stops,
    required String cancellationSummary,
    required String boardingInstructions,
  }) = _TripDetails;

  factory TripDetails.fromJson(Map<String, dynamic> json) =>
      _$TripDetailsFromJson(json);
}

/// Poltrona individual no mapa interativo do veículo.
@freezed
abstract class TripSeat with _$TripSeat {
  const factory TripSeat({
    required String id,
    required String tripId,
    required String label,
    required int row,
    required int col,
    @Default(1) int deck,
    @Default(false) bool isAccessible,
    @Default(false) bool isBlocked,
    required SeatStatus status,
    @Default(false) bool heldByCurrentUser,
    DateTime? holdExpiresAt,
  }) = _TripSeat;

  factory TripSeat.fromJson(Map<String, dynamic> json) =>
      _$TripSeatFromJson(json);
}

/// Dados nominais de um passageiro vinculado a uma poltrona.
@freezed
abstract class PassengerTicketInput with _$PassengerTicketInput {
  const factory PassengerTicketInput({
    required String tripSeatId,
    required String seatLabel,
    required String fullName,
    required String cpf,
    String? birthDate,
    required String boardingStopId,
    required String alightingStopId,
  }) = _PassengerTicketInput;

  factory PassengerTicketInput.fromJson(Map<String, dynamic> json) =>
      _$PassengerTicketInputFromJson(json);
}

/// Reserva criada antes da confirmação do pagamento Pix.
@freezed
abstract class ReservationRecord with _$ReservationRecord {
  const factory ReservationRecord({
    required String id,
    required String tenantId,
    required String buyerId,
    required String tripId,
    required ReservationStatus status,
    required int totalCents,
    required int discountCents,
    required int convenienceFeeCents,
    String? couponCode,
    required String idempotencyKey,
    required List<PassengerTicketInput> passengers,
    required List<String> holdIds,
    required DateTime createdAt,
  }) = _ReservationRecord;

  factory ReservationRecord.fromJson(Map<String, dynamic> json) =>
      _$ReservationRecordFromJson(json);
}

/// Cobrança Pix gerada para liquidar uma reserva.
@freezed
abstract class PixPaymentRecord with _$PixPaymentRecord {
  const factory PixPaymentRecord({
    required String id,
    required String reservationId,
    required String provider,
    required String providerPaymentId,
    required PixPaymentStatus status,
    required int amountCents,
    required String pixQrPayload,
    required DateTime expiresAt,
  }) = _PixPaymentRecord;

  factory PixPaymentRecord.fromJson(Map<String, dynamic> json) =>
      _$PixPaymentRecordFromJson(json);
}

/// Passagem digital emitida após pagamento confirmado.
@freezed
abstract class TicketRecord with _$TicketRecord {
  const factory TicketRecord({
    required String id,
    required String tenantId,
    required String reservationId,
    required String tripId,
    required String code,
    required TicketStatus status,
    required String qrToken,
    required DateTime issuedAt,
    required String passengerName,
    required String passengerCpfMasked,
    required String seatLabel,
    required String originCity,
    required String originState,
    required String destinationCity,
    required String destinationState,
    required DateTime departsAt,
    required DateTime arrivesAt,
    required String categoryLabel,
    required String boardingStopName,
    required int paidCents,
  }) = _TicketRecord;

  factory TicketRecord.fromJson(Map<String, dynamic> json) =>
      _$TicketRecordFromJson(json);
}

/// Banner promocional dinâmico configurável pelo painel da transportadora.
@freezed
abstract class PromoBanner with _$PromoBanner {
  const factory PromoBanner({
    required String id,
    required String badge,
    required String title,
    required String subtitle,
    required String imageAsset,
    required String originCity,
    required String destinationCity,
  }) = _PromoBanner;

  factory PromoBanner.fromJson(Map<String, dynamic> json) =>
      _$PromoBannerFromJson(json);
}

/// Destino popular exibido no carrossel horizontal da tela inicial.
@freezed
abstract class PopularDestination with _$PopularDestination {
  const factory PopularDestination({
    required String city,
    required String state,
    required String originCity,
    required int startingPriceCents,
    required String imageAsset,
  }) = _PopularDestination;

  factory PopularDestination.fromJson(Map<String, dynamic> json) =>
      _$PopularDestinationFromJson(json);
}

/// Notificação operacional exibida no centro de avisos do cabeçalho.
@freezed
abstract class AppNotificationItem with _$AppNotificationItem {
  const factory AppNotificationItem({
    required String id,
    required String title,
    required String body,
    required DateTime timestamp,
    String? ticketId,
    @Default(false) bool isRead,
  }) = _AppNotificationItem;

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationItemFromJson(json);
}
