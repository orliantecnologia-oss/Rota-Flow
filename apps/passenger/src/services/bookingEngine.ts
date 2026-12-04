import {
  calculateCancellationRefundCents,
  calculatePercentDiscountCents,
  getSaoPauloDateKey,
  maskCpf,
  type CreateReservationInput,
  type PixPayment,
  type SearchTripsInput,
  type TenantSettings,
  type Ticket,
  type TripDetails,
  type TripSeat,
  type TripSummary,
  type VehicleType,
} from '@rotaflow/shared';

export interface DemoUser {
  id: string;
  tenantId: string;
  fullName: string;
  cpf: string;
  email: string;
  phone: string;
  birthDate?: string;
  consentAt: string;
  deletedAt?: string | null;
}

export interface AuditLogEntry {
  id: string;
  tenantId: string;
  actorId: string | null;
  entity: string;
  entityId: string;
  action: string;
  at: string;
}

export interface ReservationRecord {
  id: string;
  tenantId: string;
  buyerId: string;
  tripId: string;
  status: 'awaiting_payment' | 'confirmed' | 'expired' | 'cancelled' | 'refunded' | 'needs_resolution';
  totalCents: number;
  discountCents: number;
  convenienceFeeCents: number;
  couponCode?: string;
  idempotencyKey: string;
  passengers: CreateReservationInput['passengers'];
  holdIds: string[];
  createdAt: string;
  isDemo: boolean;
}

interface SeatHoldRecord {
  id: string;
  tenantId: string;
  tripId: string;
  tripSeatId: string;
  userId: string;
  expiresAtMs: number;
  status: 'active' | 'released' | 'converted';
}

interface CouponRecord {
  code: string;
  discountType: 'percent' | 'fixed_cents';
  discountValue: number;
  active: boolean;
}

const DEMO_TENANT_ID = '11111111-1111-4111-8111-111111111111';

function makeUuid(seed: string): string {
  const clean = seed.replace(/[^a-f0-9]/gi, '').padEnd(12, '0').slice(0, 12);
  return `aaaaaaaa-aaaa-4aaa-8aaa-${clean}`;
}

function buildVanSeats(tripId: string, occupiedLabels: string[]): TripSeat[] {
  const seats: TripSeat[] = [];
  // Van 15 lugares: 5 fileiras x 3 poltronas (2 esquerda + corredor + 1 direita)
  let num = 1;
  for (let row = 1; row <= 5; row++) {
    for (const col of [0, 1, 3]) {
      const label = String(num).padStart(2, '0');
      const isOccupied = occupiedLabels.includes(label);
      seats.push({
        id: makeUuid(`${tripId.slice(-4)}0${label}`),
        tripId,
        label,
        row,
        col,
        deck: 1,
        isAccessible: label === '01' || label === '02',
        isBlocked: false,
        status: isOccupied ? 'sold' : 'available',
        heldByCurrentUser: false,
        holdExpiresAt: null,
      });
      num++;
    }
  }
  return seats;
}

function buildBusSeats(tripId: string, occupiedLabels: string[]): TripSeat[] {
  const seats: TripSeat[] = [];
  // Ônibus 44 lugares: 11 fileiras x 4 poltronas (2 esquerda + corredor + 2 direita)
  let num = 1;
  for (let row = 1; row <= 11; row++) {
    for (const col of [0, 1, 3, 4]) {
      const label = String(num).padStart(2, '0');
      const isOccupied = occupiedLabels.includes(label);
      seats.push({
        id: makeUuid(`${tripId.slice(-4)}1${label}`),
        tripId,
        label,
        row,
        col,
        deck: 1,
        isAccessible: label === '01' || label === '02',
        isBlocked: label === '44',
        status: label === '44' ? 'blocked' : isOccupied ? 'sold' : 'available',
        heldByCurrentUser: false,
        holdExpiresAt: null,
      });
      num++;
    }
  }
  return seats;
}

function buildMicroSeats(tripId: string, occupiedLabels: string[]): TripSeat[] {
  const seats: TripSeat[] = [];
  // Micro-ônibus 28 lugares: 7 fileiras x 4 poltronas
  let num = 1;
  for (let row = 1; row <= 7; row++) {
    for (const col of [0, 1, 3, 4]) {
      const label = String(num).padStart(2, '0');
      const isOccupied = occupiedLabels.includes(label);
      seats.push({
        id: makeUuid(`${tripId.slice(-4)}2${label}`),
        tripId,
        label,
        row,
        col,
        deck: 1,
        isAccessible: label === '01',
        isBlocked: false,
        status: isOccupied ? 'sold' : 'available',
        heldByCurrentUser: false,
        holdExpiresAt: null,
      });
      num++;
    }
  }
  return seats;
}

export class BookingEngine {
  private tenantSettings: TenantSettings = {
    tenantId: DEMO_TENANT_ID,
    branding: {
      brandName: 'RotaFlow',
      tagline: 'Sua próxima viagem começa aqui.',
      primaryColor: '#10243A',
      secondaryColor: '#173D59',
      accentColor: '#F28C38',
      surfaceBgColor: '#F5F7FA',
      logoUrl: null,
    },
    seatHoldMinutes: 10,
    convenienceFeeCents: 0,
    cancellationPolicy: {
      freeCancelHoursBefore: 24,
      retentionPercentAfterFreeWindow: 20,
      cutoffHoursBefore: 2,
      summaryText:
        'Cancelamento gratuito até 24h antes do embarque. Entre 24h e 2h antes, retenção de 20%.',
    },
    features: {
      online_sales: true,
      seat_selection: true,
      coupons: true,
      loyalty: false,
      boarding: false,
    },
    supportWhatsapp: '5522999990000',
    isDemo: true,
  };

  private trips: TripDetails[] = [];
  private seatsByTrip = new Map<string, TripSeat[]>();
  private holds: SeatHoldRecord[] = [];
  private reservations = new Map<string, ReservationRecord>();
  private payments = new Map<string, PixPayment>();
  private processedWebhookEvents = new Set<string>();
  private tickets = new Map<string, Ticket>();
  private auditLogs: AuditLogEntry[] = [];
  private coupons: CouponRecord[] = [
    { code: 'ROTA10', discountType: 'percent', discountValue: 10, active: true },
    { code: 'BEMVINDO', discountType: 'fixed_cents', discountValue: 1500, active: true },
  ];

  private users: DemoUser[] = [
    {
      id: '22222222-2222-4222-8222-222222222221',
      tenantId: DEMO_TENANT_ID,
      fullName: 'Rodrigo Almeida',
      cpf: '52998224725',
      email: 'rodrigo@rotaflow.demo',
      phone: '22998765432',
      birthDate: '1993-05-14',
      consentAt: new Date().toISOString(),
    },
  ];

  constructor() {
    this.seedDemoCatalog();
  }

  private seedDemoCatalog() {
    const today = new Date();
    const routes = [
      {
        originCity: 'Itaperuna',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário de Itaperuna',
        originAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        destinationCity: 'Rio de Janeiro',
        destinationState: 'RJ',
        destStop: 'Rodoviária Novo Rio',
        destAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        durationMinutes: 270,
        templates: [
          { hour: 5, min: 30, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 8490, best: false },
          { hour: 8, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 8990, best: true },
          { hour: 9, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 9990, best: false },
          { hour: 11, min: 0, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 6990, best: false },
          { hour: 14, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 9490, best: false },
          { hour: 22, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Leito', price: 11990, best: false },
        ],
      },
      {
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Itaperuna',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário de Itaperuna',
        destAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        durationMinutes: 270,
        templates: [
          { hour: 7, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 8990, best: true },
          { hour: 12, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 9990, best: false },
          { hour: 18, min: 0, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 7290, best: false },
        ],
      },
      {
        originCity: 'Itaperuna',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário de Itaperuna',
        originAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        destinationCity: 'Campos dos Goytacazes',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário Roberto Silveira',
        destAddress: 'Av. José Alves de Azevedo, s/n - Centro, Campos - RJ',
        durationMinutes: 105,
        templates: [
          { hour: 6, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 4290, best: true },
          { hour: 9, min: 0, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 3690, best: false },
          { hour: 14, min: 0, type: 'van' as VehicleType, cat: 'Van Executiva', price: 4290, best: false },
          { hour: 18, min: 30, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 3890, best: false },
        ],
      },
      {
        originCity: 'Campos dos Goytacazes',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário Roberto Silveira',
        originAddress: 'Av. José Alves de Azevedo, s/n - Centro, Campos - RJ',
        destinationCity: 'Rio de Janeiro',
        destinationState: 'RJ',
        destStop: 'Rodoviária Novo Rio',
        destAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        durationMinutes: 225,
        templates: [
          { hour: 6, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 7490, best: false },
          { hour: 8, min: 30, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 7990, best: true },
          { hour: 13, min: 0, type: 'van' as VehicleType, cat: 'Van Executiva', price: 8990, best: false },
          { hour: 17, min: 30, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 6990, best: false },
        ],
      },
      {
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Cabo Frio',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário Alexis Novellino',
        destAddress: 'Av. Júlia Kubitschek, s/n - Parque Riviera, Cabo Frio - RJ',
        durationMinutes: 165,
        templates: [
          { hour: 7, min: 0, type: 'van' as VehicleType, cat: 'Van Executiva', price: 6990, best: false },
          { hour: 9, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 6490, best: true },
          { hour: 13, min: 30, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 5990, best: false },
          { hour: 16, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 7490, best: false },
        ],
      },
      {
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'São Paulo',
        destinationState: 'SP',
        destStop: 'Terminal Rodoviário Tietê',
        destAddress: 'Av. Cruzeiro do Sul, 1800 - Santana, São Paulo - SP',
        durationMinutes: 375,
        templates: [
          { hour: 7, min: 30, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 11990, best: false },
          { hour: 10, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 12990, best: true },
          { hour: 16, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Semileito', price: 14990, best: false },
          { hour: 22, min: 30, type: 'bus' as VehicleType, cat: 'Ônibus Leito', price: 18990, best: false },
        ],
      },
      {
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Belo Horizonte',
        destinationState: 'MG',
        destStop: 'Terminal Rodoviário Gov. Israel Pinheiro',
        destAddress: 'Praça Rio Branco, 100 - Centro, Belo Horizonte - MG',
        durationMinutes: 420,
        templates: [
          { hour: 8, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 13490, best: true },
          { hour: 14, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Semileito', price: 15990, best: false },
          { hour: 21, min: 30, type: 'bus' as VehicleType, cat: 'Ônibus Leito', price: 19990, best: false },
        ],
      },
      {
        originCity: 'Campos dos Goytacazes',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário Roberto Silveira',
        originAddress: 'Av. José Alves de Azevedo, s/n - Centro, Campos - RJ',
        destinationCity: 'Vitória',
        destinationState: 'ES',
        destStop: 'Terminal Rodoviário de Vitória',
        destAddress: 'Av. Alexandre Buaiz, 350 - Ilha do Príncipe, Vitória - ES',
        durationMinutes: 240,
        templates: [
          { hour: 7, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 7890, best: true },
          { hour: 15, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 8990, best: false },
        ],
      },
      {
        originCity: 'Itaperuna',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário de Itaperuna',
        originAddress: 'Av. Cardoso Moreira, 910 - Centro, Itaperuna - RJ',
        destinationCity: 'Juiz de Fora',
        destinationState: 'MG',
        destStop: 'Terminal Rodoviário Miguel Mansur',
        destAddress: 'Av. Brasil, 9501 - São Dimas, Juiz de Fora - MG',
        durationMinutes: 210,
        templates: [
          { hour: 8, min: 0, type: 'van' as VehicleType, cat: 'Van Executiva', price: 6890, best: true },
          { hour: 16, min: 0, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 5990, best: false },
        ],
      },
      {
        originCity: 'Macaé',
        originState: 'RJ',
        originStop: 'Terminal Rodoviário Álvaro Brum',
        originAddress: 'Estrada da Virgem Santa, s/n - Macaé - RJ',
        destinationCity: 'Niterói',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário Roberto Silveira',
        destAddress: 'Av. Feliciano Sodré, s/n - Centro, Niterói - RJ',
        durationMinutes: 170,
        templates: [
          { hour: 7, min: 30, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 6490, best: true },
          { hour: 17, min: 0, type: 'van' as VehicleType, cat: 'Van Executiva', price: 7290, best: false },
        ],
      },
      {
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Búzios',
        destinationState: 'RJ',
        destStop: 'Rodoviária de Búzios (Centro)',
        destAddress: 'Estrada da Usina Velha, 222 - Centro, Armação dos Búzios - RJ',
        durationMinutes: 180,
        templates: [
          { hour: 7, min: 30, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 7290, best: true },
          { hour: 11, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 8490, best: false },
          { hour: 16, min: 0, type: 'micro' as VehicleType, cat: 'Micro-ônibus', price: 6490, best: false },
        ],
      },
      {
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Rio das Ostras',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário de Rio das Ostras',
        destAddress: 'Rod. Amaral Peixoto, s/n - Extensão do Bosque, Rio das Ostras - RJ',
        durationMinutes: 175,
        templates: [
          { hour: 8, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 6790, best: true },
          { hour: 13, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 7690, best: false },
        ],
      },
      {
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        originStop: 'Rodoviária Novo Rio',
        originAddress: 'Av. Francisco Bicalho, 1 - Santo Cristo, Rio de Janeiro - RJ',
        destinationCity: 'Arraial do Cabo',
        destinationState: 'RJ',
        destStop: 'Terminal Rodoviário de Arraial do Cabo',
        destAddress: 'Av. Leonel de Moura Brizola, s/n - Centro, Arraial do Cabo - RJ',
        durationMinutes: 175,
        templates: [
          { hour: 7, min: 0, type: 'bus' as VehicleType, cat: 'Ônibus Executivo', price: 6690, best: true },
          { hour: 14, min: 30, type: 'van' as VehicleType, cat: 'Van Executiva', price: 7890, best: false },
        ],
      },
    ];

    let idx = 1;
    // Gera viagens para os próximos 14 dias
    for (let dayOffset = 0; dayOffset < 14; dayOffset++) {
      const baseDay = new Date(today);
      baseDay.setUTCDate(today.getUTCDate() + dayOffset);

      for (const route of routes) {
        for (const tpl of route.templates) {
          const tripId = makeUuid(String(idx++).padStart(8, '0'));
          // Horário SP (-03:00) -> UTC (+3h)
          const departs = new Date(
            Date.UTC(
              baseDay.getUTCFullYear(),
              baseDay.getUTCMonth(),
              baseDay.getUTCDate(),
              tpl.hour + 3,
              tpl.min,
              0,
            ),
          );
          const arrives = new Date(departs.getTime() + route.durationMinutes * 60_000);

          const seats =
            tpl.type === 'van'
              ? buildVanSeats(tripId, ['03', '06', '11'])
              : tpl.type === 'micro'
                ? buildMicroSeats(tripId, ['02', '05', '09', '14'])
                : buildBusSeats(tripId, ['01', '04', '07', '12', '15', '22']);

          this.seatsByTrip.set(tripId, seats);

          const availableSeatsCount = seats.filter((s) => s.status === 'available').length;

          this.trips.push({
            id: tripId,
            tenantId: DEMO_TENANT_ID,
            routeName: `${route.originCity} → ${route.destinationCity}`,
            originCity: route.originCity,
            originState: route.originState,
            destinationCity: route.destinationCity,
            destinationState: route.destinationState,
            departsAt: departs.toISOString(),
            arrivesAt: arrives.toISOString(),
            durationMinutes: route.durationMinutes,
            vehicleType: tpl.type,
            categoryLabel: tpl.cat,
            vehicleModel:
              tpl.type === 'van'
                ? 'Mercedes-Benz Sprinter Executiva'
                : tpl.type === 'micro'
                  ? 'Volare Fly 9 Executivo'
                  : 'Marcopolo Paradiso G8 1200',
            amenities: ['Poltronas Individuais', 'Wi-Fi Gratuito', 'Ar-condicionado', 'Tomada USB'],
            baggageAllowance: '1 mala de até 23kg + 1 bagagem de mão',
            basePriceCents: tpl.price,
            availableSeatsCount,
            totalSeatsCount: seats.length,
            status: 'published',
            isBestOption: tpl.best,
            isDemo: true,
            cancellationSummary: this.tenantSettings.cancellationPolicy.summaryText,
            boardingInstructions: 'Apresente-se com 20 minutos de antecedência portando documento com foto.',
            stops: [
              {
                id: makeUuid(`${tripId.slice(-4)}a1`),
                stopName: route.originStop,
                city: route.originCity,
                state: route.originState,
                address: route.originAddress,
                instructions: 'Plataforma de embarque RotaFlow (sinalizada com placa laranja)',
                position: 1,
                scheduledAt: departs.toISOString(),
                allowsBoarding: true,
                allowsAlighting: false,
              },
              {
                id: makeUuid(`${tripId.slice(-4)}b2`),
                stopName: route.destStop,
                city: route.destinationCity,
                state: route.destinationState,
                address: route.destAddress,
                instructions: 'Desembarque no terminal principal',
                position: 2,
                scheduledAt: arrives.toISOString(),
                allowsBoarding: false,
                allowsAlighting: true,
              },
            ],
          });
        }
      }
    }

    // Seed 3 bilhetes demo para o usuário Rodrigo (próximo, concluído e cancelado)
    const upcomingTrip = this.trips.find(
      (t) =>
        t.originCity === 'Itaperuna' &&
        t.destinationCity === 'Rio de Janeiro' &&
        new Date(t.departsAt).getTime() > Date.now() + 25 * 3600_000,
    );
    if (upcomingTrip) {
      const ticketId = makeUuid('77770001');
      this.tickets.set(ticketId, {
        id: ticketId,
        tenantId: DEMO_TENANT_ID,
        reservationId: makeUuid('88880001'),
        tripId: upcomingTrip.id,
        code: 'RF-2026-8419',
        status: 'valid',
        qrToken: `RF.SIGNED.${ticketId}.${upcomingTrip.id}.HMAC`,
        issuedAt: new Date(Date.now() - 86400_000).toISOString(),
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
        boardingStopName: upcomingTrip.stops[0]?.stopName ?? 'Terminal Rodoviário',
        paidCents: upcomingTrip.basePriceCents,
        isDemo: true,
      });

      const pastTicketId = makeUuid('77770002');
      this.tickets.set(pastTicketId, {
        id: pastTicketId,
        tenantId: DEMO_TENANT_ID,
        reservationId: makeUuid('88880002'),
        tripId: upcomingTrip.id,
        code: 'RF-2026-6104',
        status: 'used',
        qrToken: `RF.SIGNED.${pastTicketId}.${upcomingTrip.id}.HMAC`,
        issuedAt: new Date(Date.now() - 12 * 86400_000).toISOString(),
        passengerName: 'Rodrigo Almeida',
        passengerCpfMasked: maskCpf('52998224725'),
        seatLabel: '14',
        originCity: 'Rio de Janeiro',
        originState: 'RJ',
        destinationCity: 'Cabo Frio',
        destinationState: 'RJ',
        departsAt: new Date(Date.now() - 10 * 86400_000).toISOString(),
        arrivesAt: new Date(Date.now() - 10 * 86400_000 + 165 * 60_000).toISOString(),
        categoryLabel: 'Ônibus Executivo',
        boardingStopName: 'Rodoviária Novo Rio',
        paidCents: 6490,
        isDemo: true,
      });

      const cancelledTicketId = makeUuid('77770003');
      this.tickets.set(cancelledTicketId, {
        id: cancelledTicketId,
        tenantId: DEMO_TENANT_ID,
        reservationId: makeUuid('88880003'),
        tripId: upcomingTrip.id,
        code: 'RF-2026-5028',
        status: 'cancelled',
        qrToken: `RF.SIGNED.${cancelledTicketId}.${upcomingTrip.id}.HMAC`,
        issuedAt: new Date(Date.now() - 6 * 86400_000).toISOString(),
        passengerName: 'Rodrigo Almeida',
        passengerCpfMasked: maskCpf('52998224725'),
        seatLabel: '05',
        originCity: 'Campos dos Goytacazes',
        originState: 'RJ',
        destinationCity: 'Rio de Janeiro',
        destinationState: 'RJ',
        departsAt: new Date(Date.now() + 5 * 86400_000).toISOString(),
        arrivesAt: new Date(Date.now() + 5 * 86400_000 + 225 * 60_000).toISOString(),
        categoryLabel: 'Van Executiva',
        boardingStopName: 'Terminal Rodoviário Roberto Silveira',
        paidCents: 8990,
        isDemo: true,
      });
    }
  }

  private expireHolds(nowMs = Date.now()) {
    for (const hold of this.holds) {
      if (hold.status === 'active' && hold.expiresAtMs <= nowMs) {
        hold.status = 'released';
        this.recordAudit(hold.tenantId, hold.userId, 'seat_holds', hold.id, 'expire_hold');
      }
    }
  }

  private recordAudit(
    tenantId: string,
    actorId: string | null,
    entity: string,
    entityId: string,
    action: string,
  ) {
    this.auditLogs.push({
      id: crypto.randomUUID(),
      tenantId,
      actorId,
      entity,
      entityId,
      action,
      at: new Date().toISOString(),
    });
  }

  getTenantSettings(): TenantSettings {
    return this.tenantSettings;
  }

  getCities(): string[] {
    const set = new Set<string>();
    for (const t of this.trips) {
      set.add(t.originCity);
      set.add(t.destinationCity);
    }
    return Array.from(set).sort();
  }

  searchTrips(input: SearchTripsInput, nowMs = Date.now()): TripSummary[] {
    this.expireHolds(nowMs);
    const origin = input.originCity.trim().toLowerCase();
    const dest = input.destinationCity.trim().toLowerCase();

    return this.trips
      .filter((t) => {
        if (t.status !== 'published') return false;
        if (new Date(t.departsAt).getTime() <= nowMs) return false;
        if (t.originCity.toLowerCase() !== origin) return false;
        if (t.destinationCity.toLowerCase() !== dest) return false;
        if (getSaoPauloDateKey(t.departsAt) !== input.travelDate) return false;
        const seats = this.getSeatMap(t.id, null, nowMs);
        const avail = seats.filter((s) => s.status === 'available').length;
        return avail >= input.passengersCount;
      })
      .map((t) => {
        const seats = this.getSeatMap(t.id, null, nowMs);
        const avail = seats.filter((s) => s.status === 'available').length;
        return { ...t, availableSeatsCount: avail };
      });
  }

  getTripDetails(tripId: string, nowMs = Date.now()): TripDetails | null {
    const trip = this.trips.find((t) => t.id === tripId);
    if (!trip) return null;
    const seats = this.getSeatMap(tripId, null, nowMs);
    return {
      ...trip,
      availableSeatsCount: seats.filter((s) => s.status === 'available').length,
    };
  }

  getSeatMap(tripId: string, currentUserId: string | null, nowMs = Date.now()): TripSeat[] {
    this.expireHolds(nowMs);
    const baseSeats = this.seatsByTrip.get(tripId) ?? [];
    return baseSeats.map((seat) => {
      if (seat.isBlocked) return { ...seat, status: 'blocked' };
      if (seat.status === 'sold') return { ...seat, status: 'sold' };

      const activeHold = this.holds.find(
        (h) => h.tripId === tripId && h.tripSeatId === seat.id && h.status === 'active' && h.expiresAtMs > nowMs,
      );
      if (activeHold) {
        return {
          ...seat,
          status: 'held',
          heldByCurrentUser: currentUserId !== null && activeHold.userId === currentUserId,
          holdExpiresAt: new Date(activeHold.expiresAtMs).toISOString(),
        };
      }
      return { ...seat, status: 'available', heldByCurrentUser: false, holdExpiresAt: null };
    });
  }

  /**
   * RPC transacional: tudo ou nada. Garante "uma poltrona, um bloqueio".
   */
  holdSeats(
    tripId: string,
    seatIds: string[],
    userId: string,
    nowMs = Date.now(),
  ): { holdIds: string[]; expiresAt: string } {
    this.expireHolds(nowMs);
    const trip = this.trips.find((t) => t.id === tripId && t.status === 'published');
    if (!trip) {
      throw new Error('Viagem indisponível para venda.');
    }

    // Libera holds anteriores do mesmo usuário nesta viagem antes de criar os novos
    for (const h of this.holds) {
      if (h.tripId === tripId && h.userId === userId && h.status === 'active') {
        h.status = 'released';
      }
    }

    const currentMap = this.getSeatMap(tripId, userId, nowMs);
    for (const seatId of seatIds) {
      const seat = currentMap.find((s) => s.id === seatId);
      if (!seat || seat.status === 'blocked') {
        throw new Error('Poltrona bloqueada ou inválida.');
      }
      if (seat.status === 'sold' || (seat.status === 'held' && !seat.heldByCurrentUser)) {
        throw new Error(`A poltrona ${seat.label} acabou de ser selecionada por outro passageiro.`);
      }
    }

    const expiresAtMs = nowMs + this.tenantSettings.seatHoldMinutes * 60_000;
    const newHolds: SeatHoldRecord[] = seatIds.map((seatId) => ({
      id: crypto.randomUUID(),
      tenantId: trip.tenantId,
      tripId,
      tripSeatId: seatId,
      userId,
      expiresAtMs,
      status: 'active',
    }));

    this.holds.push(...newHolds);
    this.recordAudit(trip.tenantId, userId, 'seat_holds', tripId, 'hold_seats');

    return {
      holdIds: newHolds.map((h) => h.id),
      expiresAt: new Date(expiresAtMs).toISOString(),
    };
  }

  releaseHold(tripId: string, userId: string): void {
    for (const h of this.holds) {
      if (h.tripId === tripId && h.userId === userId && h.status === 'active') {
        h.status = 'released';
        this.recordAudit(h.tenantId, userId, 'seat_holds', h.id, 'release_hold');
      }
    }
  }

  validateCoupon(code: string, subtotalCents: number): { valid: boolean; discountCents: number; message: string } {
    const clean = code.trim().toUpperCase();
    const coupon = this.coupons.find((c) => c.code === clean && c.active);
    if (!coupon) {
      return { valid: false, discountCents: 0, message: 'Cupom inválido ou expirado.' };
    }
    const discountCents =
      coupon.discountType === 'percent'
        ? calculatePercentDiscountCents(subtotalCents, coupon.discountValue)
        : Math.min(subtotalCents, coupon.discountValue);

    return {
      valid: true,
      discountCents,
      message: `Cupom ${coupon.code} aplicado com sucesso!`,
    };
  }

  createReservation(input: CreateReservationInput, userId: string, nowMs = Date.now()): ReservationRecord {
    this.expireHolds(nowMs);
    const existing = Array.from(this.reservations.values()).find(
      (r) => r.idempotencyKey === input.idempotencyKey && r.buyerId === userId,
    );
    if (existing) return existing;

    const trip = this.trips.find((t) => t.id === input.tripId);
    if (!trip) throw new Error('Viagem não encontrada.');

    const activeHolds = this.holds.filter(
      (h) => input.holdIds.includes(h.id) && h.userId === userId && h.status === 'active' && h.expiresAtMs > nowMs,
    );
    if (activeHolds.length !== input.passengers.length) {
      throw new Error('Seu tempo de reserva expirou. Selecione as poltronas novamente.');
    }

    const subtotalCents = trip.basePriceCents * input.passengers.length;
    const convenienceFeeCents = this.tenantSettings.convenienceFeeCents * input.passengers.length;
    const couponResult = input.couponCode
      ? this.validateCoupon(input.couponCode, subtotalCents)
      : { valid: false, discountCents: 0 };

    const totalCents = Math.max(0, subtotalCents + convenienceFeeCents - couponResult.discountCents);

    const record: ReservationRecord = {
      id: crypto.randomUUID(),
      tenantId: trip.tenantId,
      buyerId: userId,
      tripId: trip.id,
      status: 'awaiting_payment',
      totalCents,
      discountCents: couponResult.discountCents,
      convenienceFeeCents,
      couponCode: couponResult.valid ? input.couponCode?.trim().toUpperCase() : undefined,
      idempotencyKey: input.idempotencyKey,
      passengers: input.passengers,
      holdIds: input.holdIds,
      createdAt: new Date(nowMs).toISOString(),
      isDemo: true,
    };

    this.reservations.set(record.id, record);
    this.recordAudit(trip.tenantId, userId, 'reservations', record.id, 'create_reservation');
    return record;
  }

  createPixPayment(reservationId: string, userId: string, nowMs = Date.now()): PixPayment {
    const reservation = this.reservations.get(reservationId);
    if (!reservation || reservation.buyerId !== userId) {
      throw new Error('Reserva não encontrada.');
    }

    const existing = Array.from(this.payments.values()).find((p) => p.reservationId === reservationId);
    if (existing) return existing;

    const hold = this.holds.find((h) => reservation.holdIds.includes(h.id));
    const expiresAtMs = hold ? hold.expiresAtMs : nowMs + 10 * 60_000;

    const paymentId = crypto.randomUUID();
    const shortId = paymentId.slice(0, 8).toUpperCase();
    const pixQrPayload = `00020126580014BR.GOV.BCB.PIX0136rotaflow-demo-${shortId}5204000053039865406${(
      reservation.totalCents / 100
    ).toFixed(2)}5802BR5915ROTAFLOW DEMO6010ITAPERUNA62120508${shortId}6304ABCD`;

    const payment: PixPayment = {
      id: paymentId,
      reservationId,
      provider: 'sandbox',
      providerPaymentId: `pix_sbx_${shortId}`,
      status: 'pending',
      amountCents: reservation.totalCents,
      pixQrPayload,
      expiresAt: new Date(expiresAtMs).toISOString(),
      isDemo: true,
    };

    this.payments.set(payment.id, payment);
    this.recordAudit(reservation.tenantId, userId, 'payments', payment.id, 'create_pix_payment');
    return payment;
  }

  /**
   * Simula confirmação server-side via Webhook assinado e idempotente.
   */
  processPixWebhook(params: {
    eventId: string;
    reservationId: string;
    amountCents: number;
    nowMs?: number;
  }): { status: 'confirmed' | 'duplicate_ignored' | 'needs_resolution'; tickets: Ticket[] } {
    const nowMs = params.nowMs ?? Date.now();
    if (this.processedWebhookEvents.has(params.eventId)) {
      const existingTickets = Array.from(this.tickets.values()).filter(
        (t) => t.reservationId === params.reservationId,
      );
      return { status: 'duplicate_ignored', tickets: existingTickets };
    }

    const reservation = this.reservations.get(params.reservationId);
    if (!reservation) throw new Error('Reserva não encontrada para webhook.');

    if (params.amountCents !== reservation.totalCents) {
      throw new Error('Valor divergente no webhook de pagamento.');
    }

    this.processedWebhookEvents.add(params.eventId);

    const trip = this.trips.find((t) => t.id === reservation.tripId);
    const tripSeats = this.seatsByTrip.get(reservation.tripId) ?? [];

    // Verifica se alguma poltrona já foi vendida a outro usuário (pagamento tardio)
    const seatConflict = reservation.passengers.some((p) => {
      const s = tripSeats.find((ts) => ts.id === p.tripSeatId);
      return s?.status === 'sold';
    });

    if (seatConflict) {
      reservation.status = 'needs_resolution';
      this.recordAudit(reservation.tenantId, reservation.buyerId, 'reservations', reservation.id, 'late_payment_conflict');
      return { status: 'needs_resolution', tickets: [] };
    }

    // Marca pagamento e holds como convertidos em transação única
    const payment = Array.from(this.payments.values()).find((p) => p.reservationId === reservation.id);
    if (payment) payment.status = 'paid';

    for (const h of this.holds) {
      if (reservation.holdIds.includes(h.id)) h.status = 'converted';
    }

    reservation.status = 'confirmed';
    const createdTickets: Ticket[] = [];

    for (const p of reservation.passengers) {
      const seat = tripSeats.find((s) => s.id === p.tripSeatId);
      if (seat) seat.status = 'sold';

      const ticketId = crypto.randomUUID();
      const code = `RF-${new Date(nowMs).getFullYear()}-${Math.floor(1000 + Math.random() * 9000)}`;
      const ticket: Ticket = {
        id: ticketId,
        tenantId: reservation.tenantId,
        reservationId: reservation.id,
        tripId: reservation.tripId,
        code,
        status: 'valid',
        qrToken: `RF.SIGNED.${ticketId}.${reservation.tripId}.HMAC`,
        issuedAt: new Date(nowMs).toISOString(),
        passengerName: p.fullName,
        passengerCpfMasked: maskCpf(p.cpf),
        seatLabel: p.seatLabel,
        originCity: trip?.originCity ?? '',
        originState: trip?.originState ?? 'RJ',
        destinationCity: trip?.destinationCity ?? '',
        destinationState: trip?.destinationState ?? 'RJ',
        departsAt: trip?.departsAt ?? new Date(nowMs).toISOString(),
        arrivesAt: trip?.arrivesAt ?? new Date(nowMs).toISOString(),
        categoryLabel: trip?.categoryLabel ?? 'Van Executiva',
        boardingStopName: trip?.stops[0]?.stopName ?? 'Terminal Rodoviário',
        paidCents: Math.round(reservation.totalCents / reservation.passengers.length),
        isDemo: true,
      };
      this.tickets.set(ticket.id, ticket);
      createdTickets.push(ticket);
    }

    this.recordAudit(reservation.tenantId, reservation.buyerId, 'reservations', reservation.id, 'confirm_reservation');
    return { status: 'confirmed', tickets: createdTickets };
  }

  getReservation(reservationId: string): ReservationRecord | null {
    return this.reservations.get(reservationId) ?? null;
  }

  listMyTickets(): Ticket[] {
    return Array.from(this.tickets.values()).sort(
      (a, b) => new Date(a.departsAt).getTime() - new Date(b.departsAt).getTime(),
    );
  }

  getTicket(ticketId: string): Ticket | null {
    return this.tickets.get(ticketId) ?? null;
  }

  getCancellationQuote(ticketId: string, nowMs = Date.now()) {
    const ticket = this.tickets.get(ticketId);
    if (!ticket) throw new Error('Bilhete não encontrado.');
    const hoursUntilDeparture = (new Date(ticket.departsAt).getTime() - nowMs) / 3_600_000;
    return calculateCancellationRefundCents(
      ticket.paidCents,
      hoursUntilDeparture,
      this.tenantSettings.cancellationPolicy,
    );
  }

  requestCancellation(ticketId: string, userId: string, nowMs = Date.now()) {
    const ticket = this.tickets.get(ticketId);
    if (!ticket) throw new Error('Bilhete não encontrado.');
    if (ticket.status === 'cancelled') throw new Error('Este bilhete já foi cancelado.');

    const quote = this.getCancellationQuote(ticketId, nowMs);
    if (!quote.allowed) {
      throw new Error(quote.reason ?? 'Prazo de cancelamento expirado.');
    }

    ticket.status = 'cancelled';
    const seats = this.seatsByTrip.get(ticket.tripId) ?? [];
    const seat = seats.find((s) => s.label === ticket.seatLabel);
    if (seat) seat.status = 'available';

    this.recordAudit(ticket.tenantId, userId, 'tickets', ticket.id, 'cancel_ticket');
    return { ticket, refundCents: quote.refundCents, retentionCents: quote.retentionCents };
  }

  getDefaultUser(): DemoUser {
    return this.users[0]!;
  }

  registerUser(data: { fullName: string; cpf: string; email: string; phone: string }): DemoUser {
    const duplicate = this.users.find(
      (u) => u.email.toLowerCase() === data.email.toLowerCase() || u.cpf === data.cpf.replace(/\D/g, ''),
    );
    if (duplicate) {
      throw new Error('Já existe uma conta cadastrada com este e-mail ou CPF.');
    }
    const created: DemoUser = {
      id: crypto.randomUUID(),
      tenantId: DEMO_TENANT_ID,
      fullName: data.fullName,
      cpf: data.cpf.replace(/\D/g, ''),
      email: data.email,
      phone: data.phone.replace(/\D/g, ''),
      consentAt: new Date().toISOString(),
    };
    this.users.push(created);
    return created;
  }

  getAuditLogs(): AuditLogEntry[] {
    return [...this.auditLogs];
  }
}

export const demoBookingEngine = new BookingEngine();
