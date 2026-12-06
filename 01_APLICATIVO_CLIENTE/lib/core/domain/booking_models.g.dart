// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PassengerAccount _$PassengerAccountFromJson(Map<String, dynamic> json) =>
    _PassengerAccount(
      id: json['id'] as String,
      tenantId: json['tenantId'] as String,
      fullName: json['fullName'] as String,
      cpf: json['cpf'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      birthDate: json['birthDate'] as String?,
      consentAt: DateTime.parse(json['consentAt'] as String),
    );

Map<String, dynamic> _$PassengerAccountToJson(_PassengerAccount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tenantId': instance.tenantId,
      'fullName': instance.fullName,
      'cpf': instance.cpf,
      'email': instance.email,
      'phone': instance.phone,
      'birthDate': instance.birthDate,
      'consentAt': instance.consentAt.toIso8601String(),
    };

_TripStop _$TripStopFromJson(Map<String, dynamic> json) => _TripStop(
  id: json['id'] as String,
  stopName: json['stopName'] as String,
  city: json['city'] as String,
  state: json['state'] as String,
  address: json['address'] as String,
  instructions: json['instructions'] as String?,
  position: (json['position'] as num).toInt(),
  scheduledAt: DateTime.parse(json['scheduledAt'] as String),
  allowsBoarding: json['allowsBoarding'] as bool,
  allowsAlighting: json['allowsAlighting'] as bool,
);

Map<String, dynamic> _$TripStopToJson(_TripStop instance) => <String, dynamic>{
  'id': instance.id,
  'stopName': instance.stopName,
  'city': instance.city,
  'state': instance.state,
  'address': instance.address,
  'instructions': instance.instructions,
  'position': instance.position,
  'scheduledAt': instance.scheduledAt.toIso8601String(),
  'allowsBoarding': instance.allowsBoarding,
  'allowsAlighting': instance.allowsAlighting,
};

_TripSummary _$TripSummaryFromJson(Map<String, dynamic> json) => _TripSummary(
  id: json['id'] as String,
  tenantId: json['tenantId'] as String,
  routeName: json['routeName'] as String,
  originCity: json['originCity'] as String,
  originState: json['originState'] as String,
  destinationCity: json['destinationCity'] as String,
  destinationState: json['destinationState'] as String,
  departsAt: DateTime.parse(json['departsAt'] as String),
  arrivesAt: DateTime.parse(json['arrivesAt'] as String),
  durationMinutes: (json['durationMinutes'] as num).toInt(),
  vehicleType: $enumDecode(_$VehicleTypeEnumMap, json['vehicleType']),
  categoryLabel: json['categoryLabel'] as String,
  vehicleModel: json['vehicleModel'] as String,
  amenities: (json['amenities'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  baggageAllowance: json['baggageAllowance'] as String,
  basePriceCents: (json['basePriceCents'] as num).toInt(),
  availableSeatsCount: (json['availableSeatsCount'] as num).toInt(),
  totalSeatsCount: (json['totalSeatsCount'] as num).toInt(),
  status: $enumDecode(_$TripStatusEnumMap, json['status']),
  isBestOption: json['isBestOption'] as bool? ?? false,
);

Map<String, dynamic> _$TripSummaryToJson(_TripSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tenantId': instance.tenantId,
      'routeName': instance.routeName,
      'originCity': instance.originCity,
      'originState': instance.originState,
      'destinationCity': instance.destinationCity,
      'destinationState': instance.destinationState,
      'departsAt': instance.departsAt.toIso8601String(),
      'arrivesAt': instance.arrivesAt.toIso8601String(),
      'durationMinutes': instance.durationMinutes,
      'vehicleType': _$VehicleTypeEnumMap[instance.vehicleType]!,
      'categoryLabel': instance.categoryLabel,
      'vehicleModel': instance.vehicleModel,
      'amenities': instance.amenities,
      'baggageAllowance': instance.baggageAllowance,
      'basePriceCents': instance.basePriceCents,
      'availableSeatsCount': instance.availableSeatsCount,
      'totalSeatsCount': instance.totalSeatsCount,
      'status': _$TripStatusEnumMap[instance.status]!,
      'isBestOption': instance.isBestOption,
    };

const _$VehicleTypeEnumMap = {
  VehicleType.van: 'van',
  VehicleType.micro: 'micro',
  VehicleType.bus: 'bus',
};

const _$TripStatusEnumMap = {
  TripStatus.draft: 'draft',
  TripStatus.published: 'published',
  TripStatus.salesSuspended: 'salesSuspended',
  TripStatus.cancelled: 'cancelled',
  TripStatus.completed: 'completed',
};

_TripDetails _$TripDetailsFromJson(Map<String, dynamic> json) => _TripDetails(
  id: json['id'] as String,
  tenantId: json['tenantId'] as String,
  routeName: json['routeName'] as String,
  originCity: json['originCity'] as String,
  originState: json['originState'] as String,
  destinationCity: json['destinationCity'] as String,
  destinationState: json['destinationState'] as String,
  departsAt: DateTime.parse(json['departsAt'] as String),
  arrivesAt: DateTime.parse(json['arrivesAt'] as String),
  durationMinutes: (json['durationMinutes'] as num).toInt(),
  vehicleType: $enumDecode(_$VehicleTypeEnumMap, json['vehicleType']),
  categoryLabel: json['categoryLabel'] as String,
  vehicleModel: json['vehicleModel'] as String,
  amenities: (json['amenities'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  baggageAllowance: json['baggageAllowance'] as String,
  basePriceCents: (json['basePriceCents'] as num).toInt(),
  availableSeatsCount: (json['availableSeatsCount'] as num).toInt(),
  totalSeatsCount: (json['totalSeatsCount'] as num).toInt(),
  status: $enumDecode(_$TripStatusEnumMap, json['status']),
  isBestOption: json['isBestOption'] as bool? ?? false,
  stops: (json['stops'] as List<dynamic>)
      .map((e) => TripStop.fromJson(e as Map<String, dynamic>))
      .toList(),
  cancellationSummary: json['cancellationSummary'] as String,
  boardingInstructions: json['boardingInstructions'] as String,
);

Map<String, dynamic> _$TripDetailsToJson(_TripDetails instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tenantId': instance.tenantId,
      'routeName': instance.routeName,
      'originCity': instance.originCity,
      'originState': instance.originState,
      'destinationCity': instance.destinationCity,
      'destinationState': instance.destinationState,
      'departsAt': instance.departsAt.toIso8601String(),
      'arrivesAt': instance.arrivesAt.toIso8601String(),
      'durationMinutes': instance.durationMinutes,
      'vehicleType': _$VehicleTypeEnumMap[instance.vehicleType]!,
      'categoryLabel': instance.categoryLabel,
      'vehicleModel': instance.vehicleModel,
      'amenities': instance.amenities,
      'baggageAllowance': instance.baggageAllowance,
      'basePriceCents': instance.basePriceCents,
      'availableSeatsCount': instance.availableSeatsCount,
      'totalSeatsCount': instance.totalSeatsCount,
      'status': _$TripStatusEnumMap[instance.status]!,
      'isBestOption': instance.isBestOption,
      'stops': instance.stops,
      'cancellationSummary': instance.cancellationSummary,
      'boardingInstructions': instance.boardingInstructions,
    };

_TripSeat _$TripSeatFromJson(Map<String, dynamic> json) => _TripSeat(
  id: json['id'] as String,
  tripId: json['tripId'] as String,
  label: json['label'] as String,
  row: (json['row'] as num).toInt(),
  col: (json['col'] as num).toInt(),
  deck: (json['deck'] as num?)?.toInt() ?? 1,
  isAccessible: json['isAccessible'] as bool? ?? false,
  isBlocked: json['isBlocked'] as bool? ?? false,
  status: $enumDecode(_$SeatStatusEnumMap, json['status']),
  heldByCurrentUser: json['heldByCurrentUser'] as bool? ?? false,
  holdExpiresAt: json['holdExpiresAt'] == null
      ? null
      : DateTime.parse(json['holdExpiresAt'] as String),
);

Map<String, dynamic> _$TripSeatToJson(_TripSeat instance) => <String, dynamic>{
  'id': instance.id,
  'tripId': instance.tripId,
  'label': instance.label,
  'row': instance.row,
  'col': instance.col,
  'deck': instance.deck,
  'isAccessible': instance.isAccessible,
  'isBlocked': instance.isBlocked,
  'status': _$SeatStatusEnumMap[instance.status]!,
  'heldByCurrentUser': instance.heldByCurrentUser,
  'holdExpiresAt': instance.holdExpiresAt?.toIso8601String(),
};

const _$SeatStatusEnumMap = {
  SeatStatus.available: 'available',
  SeatStatus.held: 'held',
  SeatStatus.sold: 'sold',
  SeatStatus.blocked: 'blocked',
};

_PassengerTicketInput _$PassengerTicketInputFromJson(
  Map<String, dynamic> json,
) => _PassengerTicketInput(
  tripSeatId: json['tripSeatId'] as String,
  seatLabel: json['seatLabel'] as String,
  fullName: json['fullName'] as String,
  cpf: json['cpf'] as String,
  birthDate: json['birthDate'] as String?,
  boardingStopId: json['boardingStopId'] as String,
  alightingStopId: json['alightingStopId'] as String,
);

Map<String, dynamic> _$PassengerTicketInputToJson(
  _PassengerTicketInput instance,
) => <String, dynamic>{
  'tripSeatId': instance.tripSeatId,
  'seatLabel': instance.seatLabel,
  'fullName': instance.fullName,
  'cpf': instance.cpf,
  'birthDate': instance.birthDate,
  'boardingStopId': instance.boardingStopId,
  'alightingStopId': instance.alightingStopId,
};

_ReservationRecord _$ReservationRecordFromJson(Map<String, dynamic> json) =>
    _ReservationRecord(
      id: json['id'] as String,
      tenantId: json['tenantId'] as String,
      buyerId: json['buyerId'] as String,
      tripId: json['tripId'] as String,
      status: $enumDecode(_$ReservationStatusEnumMap, json['status']),
      totalCents: (json['totalCents'] as num).toInt(),
      discountCents: (json['discountCents'] as num).toInt(),
      convenienceFeeCents: (json['convenienceFeeCents'] as num).toInt(),
      couponCode: json['couponCode'] as String?,
      idempotencyKey: json['idempotencyKey'] as String,
      passengers: (json['passengers'] as List<dynamic>)
          .map((e) => PassengerTicketInput.fromJson(e as Map<String, dynamic>))
          .toList(),
      holdIds: (json['holdIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$ReservationRecordToJson(_ReservationRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tenantId': instance.tenantId,
      'buyerId': instance.buyerId,
      'tripId': instance.tripId,
      'status': _$ReservationStatusEnumMap[instance.status]!,
      'totalCents': instance.totalCents,
      'discountCents': instance.discountCents,
      'convenienceFeeCents': instance.convenienceFeeCents,
      'couponCode': instance.couponCode,
      'idempotencyKey': instance.idempotencyKey,
      'passengers': instance.passengers,
      'holdIds': instance.holdIds,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ReservationStatusEnumMap = {
  ReservationStatus.started: 'started',
  ReservationStatus.awaitingPayment: 'awaitingPayment',
  ReservationStatus.confirmed: 'confirmed',
  ReservationStatus.expired: 'expired',
  ReservationStatus.cancelled: 'cancelled',
  ReservationStatus.refunded: 'refunded',
  ReservationStatus.completed: 'completed',
  ReservationStatus.needsResolution: 'needsResolution',
};

_PixPaymentRecord _$PixPaymentRecordFromJson(Map<String, dynamic> json) =>
    _PixPaymentRecord(
      id: json['id'] as String,
      reservationId: json['reservationId'] as String,
      provider: json['provider'] as String,
      providerPaymentId: json['providerPaymentId'] as String,
      status: $enumDecode(_$PixPaymentStatusEnumMap, json['status']),
      amountCents: (json['amountCents'] as num).toInt(),
      pixQrPayload: json['pixQrPayload'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );

Map<String, dynamic> _$PixPaymentRecordToJson(_PixPaymentRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reservationId': instance.reservationId,
      'provider': instance.provider,
      'providerPaymentId': instance.providerPaymentId,
      'status': _$PixPaymentStatusEnumMap[instance.status]!,
      'amountCents': instance.amountCents,
      'pixQrPayload': instance.pixQrPayload,
      'expiresAt': instance.expiresAt.toIso8601String(),
    };

const _$PixPaymentStatusEnumMap = {
  PixPaymentStatus.pending: 'pending',
  PixPaymentStatus.paid: 'paid',
  PixPaymentStatus.expired: 'expired',
  PixPaymentStatus.refunded: 'refunded',
};

_TicketRecord _$TicketRecordFromJson(Map<String, dynamic> json) =>
    _TicketRecord(
      id: json['id'] as String,
      tenantId: json['tenantId'] as String,
      reservationId: json['reservationId'] as String,
      tripId: json['tripId'] as String,
      code: json['code'] as String,
      status: $enumDecode(_$TicketStatusEnumMap, json['status']),
      qrToken: json['qrToken'] as String,
      issuedAt: DateTime.parse(json['issuedAt'] as String),
      passengerName: json['passengerName'] as String,
      passengerCpfMasked: json['passengerCpfMasked'] as String,
      seatLabel: json['seatLabel'] as String,
      originCity: json['originCity'] as String,
      originState: json['originState'] as String,
      destinationCity: json['destinationCity'] as String,
      destinationState: json['destinationState'] as String,
      departsAt: DateTime.parse(json['departsAt'] as String),
      arrivesAt: DateTime.parse(json['arrivesAt'] as String),
      categoryLabel: json['categoryLabel'] as String,
      boardingStopName: json['boardingStopName'] as String,
      paidCents: (json['paidCents'] as num).toInt(),
    );

Map<String, dynamic> _$TicketRecordToJson(_TicketRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tenantId': instance.tenantId,
      'reservationId': instance.reservationId,
      'tripId': instance.tripId,
      'code': instance.code,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'qrToken': instance.qrToken,
      'issuedAt': instance.issuedAt.toIso8601String(),
      'passengerName': instance.passengerName,
      'passengerCpfMasked': instance.passengerCpfMasked,
      'seatLabel': instance.seatLabel,
      'originCity': instance.originCity,
      'originState': instance.originState,
      'destinationCity': instance.destinationCity,
      'destinationState': instance.destinationState,
      'departsAt': instance.departsAt.toIso8601String(),
      'arrivesAt': instance.arrivesAt.toIso8601String(),
      'categoryLabel': instance.categoryLabel,
      'boardingStopName': instance.boardingStopName,
      'paidCents': instance.paidCents,
    };

const _$TicketStatusEnumMap = {
  TicketStatus.valid: 'valid',
  TicketStatus.used: 'used',
  TicketStatus.cancelled: 'cancelled',
};

_PromoBanner _$PromoBannerFromJson(Map<String, dynamic> json) => _PromoBanner(
  id: json['id'] as String,
  badge: json['badge'] as String,
  title: json['title'] as String,
  subtitle: json['subtitle'] as String,
  imageAsset: json['imageAsset'] as String,
  originCity: json['originCity'] as String,
  destinationCity: json['destinationCity'] as String,
);

Map<String, dynamic> _$PromoBannerToJson(_PromoBanner instance) =>
    <String, dynamic>{
      'id': instance.id,
      'badge': instance.badge,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'imageAsset': instance.imageAsset,
      'originCity': instance.originCity,
      'destinationCity': instance.destinationCity,
    };

_PopularDestination _$PopularDestinationFromJson(Map<String, dynamic> json) =>
    _PopularDestination(
      city: json['city'] as String,
      state: json['state'] as String,
      originCity: json['originCity'] as String,
      startingPriceCents: (json['startingPriceCents'] as num).toInt(),
      imageAsset: json['imageAsset'] as String,
    );

Map<String, dynamic> _$PopularDestinationToJson(_PopularDestination instance) =>
    <String, dynamic>{
      'city': instance.city,
      'state': instance.state,
      'originCity': instance.originCity,
      'startingPriceCents': instance.startingPriceCents,
      'imageAsset': instance.imageAsset,
    };

_AppNotificationItem _$AppNotificationItemFromJson(Map<String, dynamic> json) =>
    _AppNotificationItem(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      ticketId: json['ticketId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
    );

Map<String, dynamic> _$AppNotificationItemToJson(
  _AppNotificationItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'timestamp': instance.timestamp.toIso8601String(),
  'ticketId': instance.ticketId,
  'isRead': instance.isRead,
};
