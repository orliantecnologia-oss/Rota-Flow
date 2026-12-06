import 'dart:math';

import 'package:uuid/uuid.dart';

import '../domain/booking_models.dart';
import '../network/result.dart';
import '../theme/app_tokens.dart';
import '../utils/cpf_validator.dart';
import '../utils/date_sp_formatter.dart';
import '../utils/money_formatter.dart';

/// Resultado da validação de cupom promocional.
class CouponValidationResult {
  const CouponValidationResult({
    required this.valid,
    required this.discountCents,
    required this.message,
  });

  final bool valid;
  final int discountCents;
  final String message;
}

/// Resultado do processamento de confirmação Pix.
enum PixConfirmationOutcome {
  confirmed,
  duplicateIgnored,
  needsResolution,
}

class PixConfirmationResult {
  const PixConfirmationResult({
    required this.outcome,
    required this.tickets,
  });

  final PixConfirmationOutcome outcome;
  final List<TicketRecord> tickets;
}

class _SeatHoldRecord {
  _SeatHoldRecord({
    required this.id,
    required this.tenantId,
    required this.tripId,
    required this.tripSeatId,
    required this.userId,
    required this.expiresAt,
  });

  final String id;
  final String tenantId;
  final String tripId;
  final String tripSeatId;
  final String userId;
  final DateTime expiresAt;
  String status = 'active';
}

class _CouponRecord {
  const _CouponRecord({
    required this.code,
    required this.isPercent,
    required this.value,
  });

  final String code;
  final bool isPercent;
  final int value;
}

class _TripTemplate {
  const _TripTemplate({
    required this.hour,
    required this.minute,
    required this.type,
    required this.category,
    required this.priceCents,
    this.isBest = false,
  });

  final int hour;
  final int minute;
  final VehicleType type;
  final String category;
  final int priceCents;
  final bool isBest;
}

class _RouteTemplate {
  const _RouteTemplate({
    required this.originCity,
    required this.originState,
    required this.originStop,
    required this.originAddress,
    required this.destinationCity,
    required this.destinationState,
    required this.destStop,
    required this.destAddress,
    required this.durationMinutes,
    required this.trips,
  });

  final String originCity;
  final String originState;
  final String originStop;
  final String originAddress;
  final String destinationCity;
  final String destinationState;
  final String destStop;
  final String destAddress;
  final int durationMinutes;
  final List<_TripTemplate> trips;
}

/// Motor transacional local fiel ao contrato SQL/Supabase do RotaFlow.
/// Mantém centavos inteiros, fusos em UTC->SP, holds temporários, idempotência e LGPD.
class LocalBookingEngine {
  LocalBookingEngine({DateTime Function()? clock})
      : _clock = clock ?? (() => DateTime.now().toUtc()) {
    _seedCatalog();
  }

  static const String defaultTenantId = '11111111-1111-4111-8111-111111111111';
  static const int seatHoldMinutes = 10;
  static const int convenienceFeeCents = 0;

  static const CancellationPolicyConfig cancellationPolicy =
      CancellationPolicyConfig(
    freeCancelHoursBefore: 24,
    retentionPercentAfterFreeWindow: 20,
    cutoffHoursBefore: 2,
    summaryText:
        'Cancelamento gratuito até 24h antes do embarque. Entre 24h e 2h antes, retenção de 20%.',
  );

  final DateTime Function() _clock;
  final Uuid _uuid = const Uuid();
  final Random _random = Random();

  final List<TripDetails> _trips = [];
  final Map<String, List<TripSeat>> _seatsByTrip = {};
  final List<_SeatHoldRecord> _holds = [];
  final Map<String, ReservationRecord> _reservations = {};
  final Map<String, PixPaymentRecord> _payments = {};
  final Set<String> _processedWebhookEvents = {};
  final Map<String, TicketRecord> _tickets = {};

  final List<_CouponRecord> _coupons = const [
    _CouponRecord(code: 'ROTA10', isPercent: true, value: 10),
    _CouponRecord(code: 'BEMVINDO', isPercent: false, value: 1500),
  ];

  final List<PassengerAccount> _users = [
    PassengerAccount(
      id: '22222222-2222-4222-8222-222222222221',
      tenantId: defaultTenantId,
      fullName: 'Rodrigo Almeida',
      cpf: '52998224725',
      email: 'rodrigo@rotaflow.com.br',
      phone: '22998765432',
      birthDate: '1993-05-14',
      consentAt: DateTime.utc(2026, 1, 10, 12, 0),
    ),
  ];

  TenantThemeConfig get tenantConfig => TenantThemeConfig.rotaFlowDefault;

  PassengerAccount get defaultUser => _users.first;

  List<PromoBanner> get promoBanners => const [
        PromoBanner(
          id: 'banner-rio',
          badge: 'DESTAQUE DA SEMANA',
          title: 'Itaperuna → Rio de Janeiro com conforto executivo',
          subtitle: 'Poltronas reclináveis, Wi-Fi e embarque digital com QR Code.',
          imageAsset: 'assets/images/banana-bus-hero.jpg',
          originCity: 'Itaperuna',
          destinationCity: 'Rio de Janeiro',
        ),
        PromoBanner(
          id: 'banner-regiao-dos-lagos',
          badge: 'REGIÃO DOS LAGOS',
          title: 'Cabo Frio, Búzios e Arraial a partir de R\$ 59,90',
          subtitle: 'Saídas diárias da Rodoviária Novo Rio em vans e ônibus executivos.',
          imageAsset: 'assets/images/banana-dest-buzios.jpg',
          originCity: 'Rio de Janeiro',
          destinationCity: 'Búzios',
        ),
        PromoBanner(
          id: 'banner-cupom',
          badge: 'VANTAGEM EXCLUSIVA',
          title: 'Use o cupom ROTA10 e garanta 10% de desconto no Pix',
          subtitle: 'Aplicável no resumo da sua reserva antes de concluir o pagamento.',
          imageAsset: 'assets/images/banana-van.jpg',
          originCity: 'Itaperuna',
          destinationCity: 'Campos dos Goytacazes',
        ),
      ];

  List<PopularDestination> get popularDestinations => const [
        PopularDestination(
          city: 'Rio de Janeiro',
          state: 'RJ',
          originCity: 'Itaperuna',
          startingPriceCents: 6990,
          imageAsset: 'assets/images/banana-dest-rio.jpg',
        ),
        PopularDestination(
          city: 'Cabo Frio',
          state: 'RJ',
          originCity: 'Rio de Janeiro',
          startingPriceCents: 5990,
          imageAsset: 'assets/images/banana-dest-cabofrio.jpg',
        ),
        PopularDestination(
          city: 'Búzios',
          state: 'RJ',
          originCity: 'Rio de Janeiro',
          startingPriceCents: 6490,
          imageAsset: 'assets/images/banana-dest-buzios.jpg',
        ),
        PopularDestination(
          city: 'Rio das Ostras',
          state: 'RJ',
          originCity: 'Rio de Janeiro',
          startingPriceCents: 6790,
          imageAsset: 'assets/images/banana-dest-riodasostras.jpg',
        ),
        PopularDestination(
          city: 'Arraial do Cabo',
          state: 'RJ',
          originCity: 'Rio de Janeiro',
          startingPriceCents: 6690,
          imageAsset: 'assets/images/banana-dest-arraial.jpg',
        ),
        PopularDestination(
          city: 'São Paulo',
          state: 'SP',
          originCity: 'Rio de Janeiro',
          startingPriceCents: 11990,
          imageAsset: 'assets/images/banana-dest-sp.jpg',
        ),
        PopularDestination(
          city: 'Campos dos Goytacazes',
          state: 'RJ',
          originCity: 'Itaperuna',
          startingPriceCents: 3690,
          imageAsset: 'assets/images/banana-dest-campos.jpg',
        ),
        PopularDestination(
          city: 'Belo Horizonte',
          state: 'MG',
          originCity: 'Rio de Janeiro',
          startingPriceCents: 13490,
          imageAsset: 'assets/images/banana-dest-bh.jpg',
        ),
      ];

  String _makeUuid(String seed) {
    final clean = seed
        .replaceAll(RegExp(r'[^a-f0-9]', caseSensitive: false), '')
        .padRight(12, '0');
    final tail = clean.substring(0, 12);
    return 'aaaaaaaa-aaaa-4aaa-8aaa-$tail';
  }

  List<TripSeat> _buildVanSeats(String tripId, List<String> occupiedLabels) {
    final seats = <TripSeat>[];
    var num = 1;
    final suffix = tripId.substring(tripId.length - 4);
    for (var row = 1; row <= 5; row++) {
      for (final col in [0, 1, 3]) {
        final label = num.toString().padLeft(2, '0');
        final occupied = occupiedLabels.contains(label);
        seats.add(
          TripSeat(
            id: _makeUuid('${suffix}0$label'),
            tripId: tripId,
            label: label,
            row: row,
            col: col,
            isAccessible: label == '01' || label == '02',
            status: occupied ? SeatStatus.sold : SeatStatus.available,
          ),
        );
        num++;
      }
    }
    return seats;
  }

  List<TripSeat> _buildMicroSeats(String tripId, List<String> occupiedLabels) {
    final seats = <TripSeat>[];
    var num = 1;
    final suffix = tripId.substring(tripId.length - 4);
    for (var row = 1; row <= 7; row++) {
      for (final col in [0, 1, 3, 4]) {
        final label = num.toString().padLeft(2, '0');
        final occupied = occupiedLabels.contains(label);
        seats.add(
          TripSeat(
            id: _makeUuid('${suffix}2$label'),
            tripId: tripId,
            label: label,
            row: row,
            col: col,
            isAccessible: label == '01',
            status: occupied ? SeatStatus.sold : SeatStatus.available,
          ),
        );
        num++;
      }
    }
    return seats;
  }

  List<TripSeat> _buildBusSeats(String tripId, List<String> occupiedLabels) {
    final seats = <TripSeat>[];
    var num = 1;
    final suffix = tripId.substring(tripId.length - 4);
    for (var row = 1; row <= 11; row++) {
      for (final col in [0, 1, 3, 4]) {
        final label = num.toString().padLeft(2, '0');
        final occupied = occupiedLabels.contains(label);
        final isBlocked = label == '44';
        seats.add(
          TripSeat(
            id: _makeUuid('${suffix}1$label'),
            tripId: tripId,
            label: label,
            row: row,
            col: col,
            isAccessible: label == '01' || label == '02',
            isBlocked: isBlocked,
            status: isBlocked
                ? SeatStatus.blocked
                : occupied
                    ? SeatStatus.sold
                    : SeatStatus.available,
          ),
        );
        num++;
      }
    }
    return seats;
  }

  void _seedCatalog() {
    final today = _clock();
    const routes = [
      _RouteTemplate(
        originCity: 'Itaperuna',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário de Itaperuna',
        originAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        destinationCity: 'Rio de Janeiro',
        destinationState: 'RJ',
        destStop: 'Rodoviária Novo Rio',
        destAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        durationMinutes: 270,
        trips: [
          _TripTemplate(hour: 5, minute: 30, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 8490),
          _TripTemplate(hour: 8, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 8990, isBest: true),
          _TripTemplate(hour: 9, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 9990),
          _TripTemplate(hour: 11, minute: 0, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 6990),
          _TripTemplate(hour: 14, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 9490),
          _TripTemplate(hour: 22, minute: 0, type: VehicleType.bus, category: 'Ônibus Leito', priceCents: 11990),
        ],
      ),
      _RouteTemplate(
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Itaperuna',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário de Itaperuna',
        destAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        durationMinutes: 270,
        trips: [
          _TripTemplate(hour: 7, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 8990, isBest: true),
          _TripTemplate(hour: 12, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 9990),
          _TripTemplate(hour: 18, minute: 0, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 7290),
        ],
      ),
      _RouteTemplate(
        originCity: 'Itaperuna',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário de Itaperuna',
        originAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        destinationCity: 'Campos dos Goytacazes',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário Roberto Silveira',
        destAddress: 'Av. José Alves de Azevedo, s/n - Centro, Campos - RJ',
        durationMinutes: 105,
        trips: [
          _TripTemplate(hour: 6, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 4290, isBest: true),
          _TripTemplate(hour: 9, minute: 0, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 3690),
          _TripTemplate(hour: 14, minute: 0, type: VehicleType.van, category: 'Van Executiva', priceCents: 4290),
          _TripTemplate(hour: 18, minute: 30, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 3890),
        ],
      ),
      _RouteTemplate(
        originCity: 'Campos dos Goytacazes',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário Roberto Silveira',
        originAddress: 'Av. José Alves de Azevedo, s/n - Centro, Campos - RJ',
        destinationCity: 'Rio de Janeiro',
        destinationState: 'RJ',
        destStop: 'Rodoviária Novo Rio',
        destAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        durationMinutes: 225,
        trips: [
          _TripTemplate(hour: 6, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 7490),
          _TripTemplate(hour: 8, minute: 30, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 7990, isBest: true),
          _TripTemplate(hour: 13, minute: 0, type: VehicleType.van, category: 'Van Executiva', priceCents: 8990),
          _TripTemplate(hour: 17, minute: 30, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 6990),
        ],
      ),
      _RouteTemplate(
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Cabo Frio',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário Alexis Novellino',
        destAddress: 'Av. Júlia Kubitschek, s/n - Parque Riviera, Cabo Frio - RJ',
        durationMinutes: 165,
        trips: [
          _TripTemplate(hour: 7, minute: 0, type: VehicleType.van, category: 'Van Executiva', priceCents: 6990),
          _TripTemplate(hour: 9, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 6490, isBest: true),
          _TripTemplate(hour: 13, minute: 30, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 5990),
          _TripTemplate(hour: 16, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 7490),
        ],
      ),
      _RouteTemplate(
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'São Paulo',
        destinationState: 'SP',
        destStop: 'Terminal Rodoviário Tietê',
        destAddress: 'Av. Cruzeiro do Sul, 1800 - Santana, São Paulo - SP',
        durationMinutes: 375,
        trips: [
          _TripTemplate(hour: 7, minute: 30, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 11990),
          _TripTemplate(hour: 10, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 12990, isBest: true),
          _TripTemplate(hour: 16, minute: 0, type: VehicleType.bus, category: 'Ônibus Semileito', priceCents: 14990),
          _TripTemplate(hour: 22, minute: 30, type: VehicleType.bus, category: 'Ônibus Leito', priceCents: 18990),
        ],
      ),
      _RouteTemplate(
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Belo Horizonte',
        destinationState: 'MG',
        destStop: 'Terminal Rodoviário Gov. Israel Pinheiro',
        destAddress: 'Praça Rio Branco, 100 - Centro, Belo Horizonte - MG',
        durationMinutes: 420,
        trips: [
          _TripTemplate(hour: 8, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 13490, isBest: true),
          _TripTemplate(hour: 14, minute: 0, type: VehicleType.bus, category: 'Ônibus Semileito', priceCents: 15990),
          _TripTemplate(hour: 21, minute: 30, type: VehicleType.bus, category: 'Ônibus Leito', priceCents: 19990),
        ],
      ),
      _RouteTemplate(
        originCity: 'Campos dos Goytacazes',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário Roberto Silveira',
        originAddress: 'Av. José Alves de Azevedo, s/n - Centro, Campos - RJ',
        destinationCity: 'Vitória',
        destinationState: 'ES',
        destStop: 'Terminal Rodoviário de Vitória',
        destAddress: 'Av. Alexandre Buaiz, 350 - Ilha do Príncipe, Vitória - ES',
        durationMinutes: 240,
        trips: [
          _TripTemplate(hour: 7, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 7890, isBest: true),
          _TripTemplate(hour: 15, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 8990),
        ],
      ),
      _RouteTemplate(
        originCity: 'Itaperuna',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário de Itaperuna',
        originAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        destinationCity: 'Juiz de Fora',
        destinationState: 'MG',
        destStop: 'Terminal Rodoviário Miguel Mansur',
        destAddress: 'Av. Brasil, 9501 - São Dimas, Juiz de Fora - MG',
        durationMinutes: 210,
        trips: [
          _TripTemplate(hour: 8, minute: 0, type: VehicleType.van, category: 'Van Executiva', priceCents: 6890, isBest: true),
          _TripTemplate(hour: 16, minute: 0, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 5990),
        ],
      ),
      _RouteTemplate(
        originCity: 'Macaé',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário Álvaro Brum',
        originAddress: 'Estrada da Virgem Santa, s/n - Macaé - RJ',
        destinationCity: 'Niterói',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário Roberto Silveira',
        destAddress: 'Av. Feliciano Sodré, s/n - Centro, Niterói - RJ',
        durationMinutes: 170,
        trips: [
          _TripTemplate(hour: 7, minute: 30, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 6490, isBest: true),
          _TripTemplate(hour: 17, minute: 0, type: VehicleType.van, category: 'Van Executiva', priceCents: 7290),
        ],
      ),
      _RouteTemplate(
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Búzios',
        destinationState: 'RJ',
        destStop: 'Rodoviária de Búzios (Centro)',
        destAddress: 'Estrada da Usina Velha, 222 - Centro, Armação dos Búzios - RJ',
        durationMinutes: 180,
        trips: [
          _TripTemplate(hour: 7, minute: 30, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 7290, isBest: true),
          _TripTemplate(hour: 11, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 8490),
          _TripTemplate(hour: 16, minute: 0, type: VehicleType.micro, category: 'Micro-ônibus', priceCents: 6490),
        ],
      ),
      _RouteTemplate(
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Rio das Ostras',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário de Rio das Ostras',
        destAddress: 'Rod. Amaral Peixoto, s/n - Extensão do Bosque, Rio das Ostras - RJ',
        durationMinutes: 175,
        trips: [
          _TripTemplate(hour: 8, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 6790, isBest: true),
          _TripTemplate(hour: 13, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 7690),
        ],
      ),
      _RouteTemplate(
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Arraial do Cabo',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário de Arraial do Cabo',
        destAddress: 'Av. Leonel de Moura Brizola, s/n - Centro, Arraial do Cabo - RJ',
        durationMinutes: 175,
        trips: [
          _TripTemplate(hour: 7, minute: 0, type: VehicleType.bus, category: 'Ônibus Executivo', priceCents: 6690, isBest: true),
          _TripTemplate(hour: 14, minute: 30, type: VehicleType.van, category: 'Van Executiva', priceCents: 7890),
        ],
      ),
    ];

    var idx = 1;
    final spBase = toSaoPauloWallTime(today);
    for (var dayOffset = 0; dayOffset < 14; dayOffset++) {
      final targetDay = DateTime.utc(spBase.year, spBase.month, spBase.day + dayOffset);

      for (final route in routes) {
        for (final tpl in route.trips) {
          final tripId = _makeUuid((idx++).toString().padLeft(8, '0'));
          final departs = fromSaoPauloWallTimeToUtc(
            targetDay.year,
            targetDay.month,
            targetDay.day,
            tpl.hour,
            tpl.minute,
          );
          final arrives = departs.add(Duration(minutes: route.durationMinutes));

          final seats = switch (tpl.type) {
            VehicleType.van => _buildVanSeats(tripId, const ['03', '06', '11']),
            VehicleType.micro => _buildMicroSeats(tripId, const ['02', '05', '09', '14']),
            VehicleType.bus => _buildBusSeats(
                tripId,
                const ['01', '04', '07', '12', '15', '22'],
              ),
          };
          _seatsByTrip[tripId] = seats;

          final availCount =
              seats.where((s) => s.status == SeatStatus.available).length;
          final suffix = tripId.substring(tripId.length - 4);

          _trips.add(
            TripDetails(
              id: tripId,
              tenantId: defaultTenantId,
              routeName: '${route.originCity} → ${route.destinationCity}',
              originCity: route.originCity,
              originState: route.originState,
              destinationCity: route.destinationCity,
              destinationState: route.destinationState,
              departsAt: departs,
              arrivesAt: arrives,
              durationMinutes: route.durationMinutes,
              vehicleType: tpl.type,
              categoryLabel: tpl.category,
              vehicleModel: switch (tpl.type) {
                VehicleType.van => 'Mercedes-Benz Sprinter Executiva',
                VehicleType.micro => 'Volare Fly 9 Executivo',
                VehicleType.bus => 'Marcopolo Paradiso G8 1200',
              },
              amenities: const [
                'Poltronas Individuais',
                'Wi-Fi Gratuito',
                'Ar-condicionado',
                'Tomada USB',
              ],
              baggageAllowance: '1 mala de até 23kg + 1 bagagem de mão',
              basePriceCents: tpl.priceCents,
              availableSeatsCount: availCount,
              totalSeatsCount: seats.length,
              status: TripStatus.published,
              isBestOption: tpl.isBest,
              cancellationSummary: cancellationPolicy.summaryText,
              boardingInstructions:
                  'Apresente-se com 20 minutos de antecedência portando documento oficial com foto.',
              stops: [
                TripStop(
                  id: _makeUuid('${suffix}a1'),
                  stopName: route.originStop,
                  city: route.originCity,
                  state: route.originState,
                  address: route.originAddress,
                  instructions:
                      'Plataforma de embarque RotaFlow (sinalizada com placa laranja)',
                  position: 1,
                  scheduledAt: departs,
                  allowsBoarding: true,
                  allowsAlighting: false,
                ),
                TripStop(
                  id: _makeUuid('${suffix}b2'),
                  stopName: route.destStop,
                  city: route.destinationCity,
                  state: route.destinationState,
                  address: route.destAddress,
                  instructions: 'Desembarque no terminal principal',
                  position: 2,
                  scheduledAt: arrives,
                  allowsBoarding: false,
                  allowsAlighting: true,
                ),
              ],
            ),
          );
        }
      }
    }

    // Seed inicial de 3 passagens do passageiro (próxima, concluída e cancelada)
    TripDetails? upcomingTrip;
    for (final t in _trips) {
      if (t.originCity == 'Itaperuna' &&
          t.destinationCity == 'Rio de Janeiro' &&
          t.departsAt.difference(today).inHours > 25) {
        upcomingTrip = t;
        break;
      }
    }

    if (upcomingTrip != null) {
      final t1 = _makeUuid('77770001');
      _tickets[t1] = TicketRecord(
        id: t1,
        tenantId: defaultTenantId,
        reservationId: _makeUuid('88880001'),
        tripId: upcomingTrip.id,
        code: 'RF-2026-8419',
        status: TicketStatus.valid,
        qrToken: 'RF.SIGNED.$t1.${upcomingTrip.id}.HMAC',
        issuedAt: today.subtract(const Duration(days: 1)),
        passengerName: 'Rodrigo Almeida',
        passengerCpfMasked: maskCpf('52998224725'),
        seatLabel: '08',
        originCity: upcomingTrip.originCity,
        originState: upcomingTrip.originState,
        destinationCity: upcomingTrip.destinationCity,
        destinationState: upcomingTrip.destinationState,
        departsAt: upcomingTrip.departsAt,
        arrivesAt: upcomingTrip.arrivesAt,
        categoryLabel: upcomingTrip.categoryLabel,
        boardingStopName: upcomingTrip.stops.first.stopName,
        paidCents: upcomingTrip.basePriceCents,
      );

      final t2 = _makeUuid('77770002');
      final pastDep = today.subtract(const Duration(days: 10));
      _tickets[t2] = TicketRecord(
        id: t2,
        tenantId: defaultTenantId,
        reservationId: _makeUuid('88880002'),
        tripId: upcomingTrip.id,
        code: 'RF-2026-6104',
        status: TicketStatus.used,
        qrToken: 'RF.SIGNED.$t2.${upcomingTrip.id}.HMAC',
        issuedAt: today.subtract(const Duration(days: 12)),
        passengerName: 'Rodrigo Almeida',
        passengerCpfMasked: maskCpf('52998224725'),
        seatLabel: '14',
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        destinationCity: 'Cabo Frio',
        destinationState: 'RJ',
        departsAt: pastDep,
        arrivesAt: pastDep.add(const Duration(minutes: 165)),
        categoryLabel: 'Ônibus Executivo',
        boardingStopName: 'Rodoviária Novo Rio',
        paidCents: 6490,
      );

      final t3 = _makeUuid('77770003');
      final futDep = today.add(const Duration(days: 5));
      _tickets[t3] = TicketRecord(
        id: t3,
        tenantId: defaultTenantId,
        reservationId: _makeUuid('88880003'),
        tripId: upcomingTrip.id,
        code: 'RF-2026-5028',
        status: TicketStatus.cancelled,
        qrToken: 'RF.SIGNED.$t3.${upcomingTrip.id}.HMAC',
        issuedAt: today.subtract(const Duration(days: 6)),
        passengerName: 'Rodrigo Almeida',
        passengerCpfMasked: maskCpf('52998224725'),
        seatLabel: '05',
        originCity: 'Campos dos Goytacazes',
        originState: 'RJ',
        destinationCity: 'Rio de Janeiro',
        destinationState: 'RJ',
        departsAt: futDep,
        arrivesAt: futDep.add(const Duration(minutes: 225)),
        categoryLabel: 'Van Executiva',
        boardingStopName: 'Terminal Rodoviário Roberto Silveira',
        paidCents: 8990,
      );
    }
  }

  void _expireHolds(DateTime now) {
    for (final hold in _holds) {
      if (hold.status == 'active' && !hold.expiresAt.isAfter(now)) {
        hold.status = 'released';
      }
    }
  }

  /// Lista todas as cidades únicas de origem e destino ordenadas alfabeticamente.
  List<String> getCities() {
    final set = <String>{};
    for (final t in _trips) {
      set.add(t.originCity);
      set.add(t.destinationCity);
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Busca viagens publicadas futuras com assentos livres suficientes.
  List<TripSummary> searchTrips({
    required String originCity,
    required String destinationCity,
    required String travelDateKey,
    required int passengersCount,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? _clock();
    _expireHolds(now);
    final orig = originCity.trim().toLowerCase();
    final dest = destinationCity.trim().toLowerCase();

    final results = <TripSummary>[];
    for (final t in _trips) {
      if (t.status != TripStatus.published) continue;
      if (!t.departsAt.isAfter(now)) continue;
      if (t.originCity.toLowerCase() != orig) continue;
      if (t.destinationCity.toLowerCase() != dest) continue;
      if (getSaoPauloDateKey(t.departsAt) != travelDateKey) continue;

      final seats = getSeatMap(t.id, null, nowOverride: now);
      final avail = seats.where((s) => s.status == SeatStatus.available).length;
      if (avail < passengersCount) continue;

      results.add(
        TripSummary(
          id: t.id,
          tenantId: t.tenantId,
          routeName: t.routeName,
          originCity: t.originCity,
          originState: t.originState,
          destinationCity: t.destinationCity,
          destinationState: t.destinationState,
          departsAt: t.departsAt,
          arrivesAt: t.arrivesAt,
          durationMinutes: t.durationMinutes,
          vehicleType: t.vehicleType,
          categoryLabel: t.categoryLabel,
          vehicleModel: t.vehicleModel,
          amenities: t.amenities,
          baggageAllowance: t.baggageAllowance,
          basePriceCents: t.basePriceCents,
          availableSeatsCount: avail,
          totalSeatsCount: t.totalSeatsCount,
          status: t.status,
          isBestOption: t.isBestOption,
        ),
      );
    }
    return results;
  }

  /// Retorna detalhes da viagem com contagem atualizada de poltronas livres.
  TripDetails? getTripDetails(String tripId, {DateTime? nowOverride}) {
    final now = nowOverride ?? _clock();
    TripDetails? trip;
    for (final t in _trips) {
      if (t.id == tripId) {
        trip = t;
        break;
      }
    }
    if (trip == null) return null;
    final seats = getSeatMap(tripId, null, nowOverride: now);
    final avail = seats.where((s) => s.status == SeatStatus.available).length;
    return trip.copyWith(availableSeatsCount: avail);
  }

  /// Calcula o mapa de poltronas atualizado considerando bloqueios temporários ativos.
  List<TripSeat> getSeatMap(
    String tripId,
    String? currentUserId, {
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? _clock();
    _expireHolds(now);
    final baseSeats = _seatsByTrip[tripId] ?? const [];

    return baseSeats.map((seat) {
      if (seat.isBlocked) return seat.copyWith(status: SeatStatus.blocked);
      if (seat.status == SeatStatus.sold) return seat.copyWith(status: SeatStatus.sold);

      _SeatHoldRecord? activeHold;
      for (final h in _holds) {
        if (h.tripId == tripId &&
            h.tripSeatId == seat.id &&
            h.status == 'active' &&
            h.expiresAt.isAfter(now)) {
          activeHold = h;
          break;
        }
      }

      if (activeHold != null) {
        return seat.copyWith(
          status: SeatStatus.held,
          heldByCurrentUser:
              currentUserId != null && activeHold.userId == currentUserId,
          holdExpiresAt: activeHold.expiresAt,
        );
      }

      return seat.copyWith(
        status: SeatStatus.available,
        heldByCurrentUser: false,
        holdExpiresAt: null,
      );
    }).toList(growable: false);
  }

  /// Bloqueia poltronas de forma transacional (tudo ou nada).
  ({List<String> holdIds, DateTime expiresAt}) holdSeats({
    required String tripId,
    required List<String> seatIds,
    required String userId,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? _clock();
    _expireHolds(now);

    if (seatIds.isEmpty) {
      throw const AppFailure(
        message: 'Selecione pelo menos uma poltrona para continuar.',
        code: 'empty_seats',
      );
    }

    TripDetails? trip;
    for (final t in _trips) {
      if (t.id == tripId && t.status == TripStatus.published) {
        trip = t;
        break;
      }
    }
    if (trip == null) {
      throw const AppFailure(
        message: 'Viagem indisponível para reserva no momento.',
        code: 'trip_unavailable',
      );
    }

    // Libera bloqueios anteriores do mesmo usuário nesta viagem
    for (final h in _holds) {
      if (h.tripId == tripId && h.userId == userId && h.status == 'active') {
        h.status = 'released';
      }
    }

    final currentMap = getSeatMap(tripId, userId, nowOverride: now);
    for (final seatId in seatIds) {
      TripSeat? seat;
      for (final s in currentMap) {
        if (s.id == seatId) {
          seat = s;
          break;
        }
      }
      if (seat == null || seat.status == SeatStatus.blocked) {
        throw const AppFailure(
          message: 'Poltrona bloqueada ou inválida.',
          code: 'seat_blocked',
        );
      }
      if (seat.status == SeatStatus.sold ||
          (seat.status == SeatStatus.held && !seat.heldByCurrentUser)) {
        throw AppFailure(
          message:
              'A poltrona ${seat.label} acabou de ser selecionada por outro passageiro.',
          code: 'seat_conflict',
        );
      }
    }

    final expiresAt = now.add(const Duration(minutes: seatHoldMinutes));
    final newHolds = seatIds
        .map(
          (seatId) => _SeatHoldRecord(
            id: _uuid.v4(),
            tenantId: trip!.tenantId,
            tripId: tripId,
            tripSeatId: seatId,
            userId: userId,
            expiresAt: expiresAt,
          ),
        )
        .toList(growable: false);

    _holds.addAll(newHolds);
    return (
      holdIds: newHolds.map((h) => h.id).toList(growable: false),
      expiresAt: expiresAt,
    );
  }

  /// Libera o bloqueio temporário ativo do usuário na viagem.
  void releaseHold(String tripId, String userId) {
    for (final h in _holds) {
      if (h.tripId == tripId && h.userId == userId && h.status == 'active') {
        h.status = 'released';
      }
    }
  }

  /// Valida um código de cupom promocional sobre o subtotal em centavos.
  CouponValidationResult validateCoupon(String rawCode, int subtotalCents) {
    final clean = rawCode.trim().toUpperCase();
    _CouponRecord? found;
    for (final c in _coupons) {
      if (c.code == clean) {
        found = c;
        break;
      }
    }
    if (found == null) {
      return const CouponValidationResult(
        valid: false,
        discountCents: 0,
        message: 'Cupom inválido ou expirado.',
      );
    }

    final discount = found.isPercent
        ? calculatePercentDiscountCents(subtotalCents, found.value)
        : found.value.clamp(0, subtotalCents);

    return CouponValidationResult(
      valid: true,
      discountCents: discount,
      message: 'Cupom ${found.code} aplicado com sucesso!',
    );
  }

  /// Cria uma reserva idempotente validando holds ativos e calculando totais em centavos.
  ReservationRecord createReservation({
    required String tripId,
    required List<String> holdIds,
    required List<PassengerTicketInput> passengers,
    String? couponCode,
    required String idempotencyKey,
    required String userId,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? _clock();
    _expireHolds(now);

    for (final r in _reservations.values) {
      if (r.idempotencyKey == idempotencyKey && r.buyerId == userId) {
        return r;
      }
    }

    TripDetails? trip;
    for (final t in _trips) {
      if (t.id == tripId) {
        trip = t;
        break;
      }
    }
    if (trip == null) {
      throw const AppFailure(
        message: 'Viagem não encontrada.',
        code: 'trip_not_found',
      );
    }

    final activeHolds = _holds.where(
      (h) =>
          holdIds.contains(h.id) &&
          h.userId == userId &&
          h.status == 'active' &&
          h.expiresAt.isAfter(now),
    );
    if (activeHolds.length != passengers.length) {
      throw const AppFailure(
        message: 'Seu tempo de reserva expirou. Selecione as poltronas novamente.',
        code: 'hold_expired',
      );
    }

    final subtotalCents = trip.basePriceCents * passengers.length;
    final totalFeeCents = convenienceFeeCents * passengers.length;
    final couponResult = couponCode != null && couponCode.trim().isNotEmpty
        ? validateCoupon(couponCode, subtotalCents)
        : const CouponValidationResult(valid: false, discountCents: 0, message: '');

    final totalCents = (subtotalCents + totalFeeCents - couponResult.discountCents)
        .clamp(0, subtotalCents + totalFeeCents);

    final record = ReservationRecord(
      id: _uuid.v4(),
      tenantId: trip.tenantId,
      buyerId: userId,
      tripId: trip.id,
      status: ReservationStatus.awaitingPayment,
      totalCents: totalCents,
      discountCents: couponResult.discountCents,
      convenienceFeeCents: totalFeeCents,
      couponCode: couponResult.valid ? couponCode?.trim().toUpperCase() : null,
      idempotencyKey: idempotencyKey,
      passengers: passengers,
      holdIds: holdIds,
      createdAt: now,
    );

    _reservations[record.id] = record;
    return record;
  }

  /// Gera cobrança Pix vinculada ao prazo do hold da reserva.
  PixPaymentRecord createPixPayment({
    required String reservationId,
    required String userId,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? _clock();
    final reservation = _reservations[reservationId];
    if (reservation == null || reservation.buyerId != userId) {
      throw const AppFailure(
        message: 'Reserva não encontrada.',
        code: 'reservation_not_found',
      );
    }

    for (final p in _payments.values) {
      if (p.reservationId == reservationId) return p;
    }

    DateTime expiresAt = now.add(const Duration(minutes: seatHoldMinutes));
    for (final h in _holds) {
      if (reservation.holdIds.contains(h.id)) {
        expiresAt = h.expiresAt;
        break;
      }
    }

    final paymentId = _uuid.v4();
    final shortId = paymentId.substring(0, 8).toUpperCase();
    final formattedValue = (reservation.totalCents / 100).toStringAsFixed(2);
    final pixPayload =
        '00020126580014BR.GOV.BCB.PIX0136rotaflow-pag-$shortId'
        '5204000053039865406$formattedValue'
        '5802BR5915ROTAFLOW MOBIL6010ITAPERUNA62120508$shortId'
        '6304ABCD';

    final payment = PixPaymentRecord(
      id: paymentId,
      reservationId: reservationId,
      provider: 'pix_instant',
      providerPaymentId: 'pix_$shortId',
      status: PixPaymentStatus.pending,
      amountCents: reservation.totalCents,
      pixQrPayload: pixPayload,
      expiresAt: expiresAt,
    );

    _payments[payment.id] = payment;
    return payment;
  }

  /// Processa a confirmação de pagamento com idempotência e emissão de bilhetes.
  PixConfirmationResult processPixConfirmation({
    required String eventId,
    required String reservationId,
    required int amountCents,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? _clock();

    if (_processedWebhookEvents.contains(eventId)) {
      final existing = _tickets.values
          .where((t) => t.reservationId == reservationId)
          .toList(growable: false);
      return PixConfirmationResult(
        outcome: PixConfirmationOutcome.duplicateIgnored,
        tickets: existing,
      );
    }

    final reservation = _reservations[reservationId];
    if (reservation == null) {
      throw const AppFailure(
        message: 'Reserva não encontrada para confirmação.',
        code: 'reservation_not_found',
      );
    }

    if (amountCents != reservation.totalCents) {
      throw const AppFailure(
        message: 'Valor divergente na confirmação do pagamento.',
        code: 'amount_mismatch',
      );
    }

    _processedWebhookEvents.add(eventId);

    TripDetails? trip;
    for (final t in _trips) {
      if (t.id == reservation.tripId) {
        trip = t;
        break;
      }
    }

    final tripSeats = _seatsByTrip[reservation.tripId] ?? <TripSeat>[];
    final hasConflict = reservation.passengers.any((p) {
      for (final s in tripSeats) {
        if (s.id == p.tripSeatId && s.status == SeatStatus.sold) return true;
      }
      return false;
    });

    if (hasConflict) {
      _reservations[reservation.id] =
          reservation.copyWith(status: ReservationStatus.needsResolution);
      return const PixConfirmationResult(
        outcome: PixConfirmationOutcome.needsResolution,
        tickets: [],
      );
    }

    for (final entry in _payments.entries) {
      if (entry.value.reservationId == reservation.id) {
        _payments[entry.key] = entry.value.copyWith(status: PixPaymentStatus.paid);
      }
    }

    for (final h in _holds) {
      if (reservation.holdIds.contains(h.id)) {
        h.status = 'converted';
      }
    }

    _reservations[reservation.id] =
        reservation.copyWith(status: ReservationStatus.confirmed);

    final createdTickets = <TicketRecord>[];
    final unitPaidCents = reservation.passengers.isEmpty
        ? reservation.totalCents
        : (reservation.totalCents / reservation.passengers.length).round();

    for (final p in reservation.passengers) {
      for (var i = 0; i < tripSeats.length; i++) {
        if (tripSeats[i].id == p.tripSeatId) {
          tripSeats[i] = tripSeats[i].copyWith(status: SeatStatus.sold);
          break;
        }
      }

      final ticketId = _uuid.v4();
      final randomNum = 1000 + _random.nextInt(9000);
      final spNow = toSaoPauloWallTime(now);
      final code = 'RF-${spNow.year}-$randomNum';

      final ticket = TicketRecord(
        id: ticketId,
        tenantId: reservation.tenantId,
        reservationId: reservation.id,
        tripId: reservation.tripId,
        code: code,
        status: TicketStatus.valid,
        qrToken: 'RF.SIGNED.$ticketId.${reservation.tripId}.HMAC',
        issuedAt: now,
        passengerName: p.fullName,
        passengerCpfMasked: maskCpf(p.cpf),
        seatLabel: p.seatLabel,
        originCity: trip?.originCity ?? '',
        originState: trip?.originState ?? 'RJ',
        destinationCity: trip?.destinationCity ?? '',
        destinationState: trip?.destinationState ?? 'RJ',
        departsAt: trip?.departsAt ?? now,
        arrivesAt: trip?.arrivesAt ?? now,
        categoryLabel: trip?.categoryLabel ?? 'Van Executiva',
        boardingStopName: trip?.stops.first.stopName ?? 'Terminal Rodoviário',
        paidCents: unitPaidCents,
      );

      _tickets[ticket.id] = ticket;
      createdTickets.add(ticket);
    }

    return PixConfirmationResult(
      outcome: PixConfirmationOutcome.confirmed,
      tickets: createdTickets,
    );
  }

  /// Consulta uma reserva pelo identificador.
  ReservationRecord? getReservation(String reservationId) =>
      _reservations[reservationId];

  /// Lista todas as passagens ordenadas pela data de embarque.
  List<TicketRecord> listMyTickets() {
    final list = _tickets.values.toList()
      ..sort((a, b) => a.departsAt.compareTo(b.departsAt));
    return list;
  }

  /// Busca uma passagem específica pelo identificador.
  TicketRecord? getTicket(String ticketId) => _tickets[ticketId];

  /// Simula condições de cancelamento e reembolso para um bilhete.
  CancellationQuote getCancellationQuote(String ticketId, {DateTime? nowOverride}) {
    final now = nowOverride ?? _clock();
    final ticket = _tickets[ticketId];
    if (ticket == null) {
      throw const AppFailure(
        message: 'Passagem não encontrada.',
        code: 'ticket_not_found',
      );
    }
    final hoursUntilDeparture =
        ticket.departsAt.difference(now).inMinutes / 60.0;
    return calculateCancellationRefundCents(
      paidCents: ticket.paidCents,
      hoursUntilDeparture: hoursUntilDeparture,
      policy: cancellationPolicy,
    );
  }

  /// Cancela uma passagem válida, libera a poltrona e retorna os valores calculados.
  ({TicketRecord ticket, int refundCents, int retentionCents}) requestCancellation({
    required String ticketId,
    required String userId,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? _clock();
    final ticket = _tickets[ticketId];
    if (ticket == null) {
      throw const AppFailure(
        message: 'Passagem não encontrada.',
        code: 'ticket_not_found',
      );
    }
    if (ticket.status == TicketStatus.cancelled) {
      throw const AppFailure(
        message: 'Esta passagem já foi cancelada.',
        code: 'already_cancelled',
      );
    }

    final quote = getCancellationQuote(ticketId, nowOverride: now);
    if (!quote.allowed) {
      throw AppFailure(
        message: quote.reason ?? 'Prazo de cancelamento expirado.',
        code: 'cancellation_window_closed',
      );
    }

    final cancelledTicket = ticket.copyWith(status: TicketStatus.cancelled);
    _tickets[ticketId] = cancelledTicket;

    final seats = _seatsByTrip[ticket.tripId];
    if (seats != null) {
      for (var i = 0; i < seats.length; i++) {
        if (seats[i].label == ticket.seatLabel) {
          seats[i] = seats[i].copyWith(status: SeatStatus.available);
          break;
        }
      }
    }

    return (
      ticket: cancelledTicket,
      refundCents: quote.refundCents,
      retentionCents: quote.retentionCents,
    );
  }

  /// Autentica um passageiro por e-mail/telefone ou código de verificação.
  PassengerAccount signIn({required String identifier}) {
    final normalized = identifier.trim().toLowerCase();
    for (final u in _users) {
      if (u.email.toLowerCase() == normalized ||
          u.phone == normalized.replaceAll(RegExp(r'\D'), '')) {
        return u;
      }
    }
    return defaultUser;
  }

  /// Cria uma nova conta validando unicidade de e-mail e CPF.
  PassengerAccount registerUser({
    required String fullName,
    required String cpf,
    required String email,
    required String phone,
  }) {
    final cleanDoc = cleanCpf(cpf);
    final emailLower = email.trim().toLowerCase();

    for (final u in _users) {
      if (u.email.toLowerCase() == emailLower || u.cpf == cleanDoc) {
        throw const AppFailure(
          message: 'Já existe uma conta cadastrada com este e-mail ou CPF.',
          code: 'duplicate_account',
        );
      }
    }

    final created = PassengerAccount(
      id: _uuid.v4(),
      tenantId: defaultTenantId,
      fullName: fullName.trim(),
      cpf: cleanDoc,
      email: email.trim(),
      phone: phone.replaceAll(RegExp(r'\D'), ''),
      consentAt: _clock(),
    );
    _users.add(created);
    return created;
  }

  /// Gera notificações operacionais reais baseadas nas passagens do usuário.
  List<AppNotificationItem> listNotifications() {
    final now = _clock();
    final list = <AppNotificationItem>[];
    for (final t in listMyTickets()) {
      if (t.status == TicketStatus.valid && t.departsAt.isAfter(now)) {
        list.add(
          AppNotificationItem(
            id: 'notif_${t.id}',
            title: 'Embarque confirmado • ${t.originCity} → ${t.destinationCity}',
            body:
                '${formatDateSp(t.departsAt)} às ${formatTimeSp(t.departsAt)} • Poltrona ${t.seatLabel} (${t.boardingStopName}).',
            timestamp: t.issuedAt,
            ticketId: t.id,
          ),
        );
      }
    }
    return list;
  }
}
