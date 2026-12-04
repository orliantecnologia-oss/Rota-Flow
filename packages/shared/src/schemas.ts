import { z } from 'zod';
import { isValidCpf } from './cpf.js';

export const RoleNameSchema = z.enum([
  'owner',
  'ops_manager',
  'agent',
  'finance',
  'driver',
  'boarding_inspector',
  'passenger',
]);
export type RoleName = z.infer<typeof RoleNameSchema>;

export const VehicleTypeSchema = z.enum(['van', 'micro', 'bus']);
export type VehicleType = z.infer<typeof VehicleTypeSchema>;

export const TripStatusSchema = z.enum([
  'draft',
  'published',
  'sales_suspended',
  'cancelled',
  'completed',
]);
export type TripStatus = z.infer<typeof TripStatusSchema>;

export const SeatStatusSchema = z.enum(['available', 'held', 'sold', 'blocked']);
export type SeatStatus = z.infer<typeof SeatStatusSchema>;

export const ReservationStatusSchema = z.enum([
  'started',
  'awaiting_payment',
  'confirmed',
  'expired',
  'cancelled',
  'refunded',
  'completed',
  'needs_resolution',
]);
export type ReservationStatus = z.infer<typeof ReservationStatusSchema>;

export const TicketStatusSchema = z.enum(['valid', 'used', 'cancelled']);
export type TicketStatus = z.infer<typeof TicketStatusSchema>;

export const TenantBrandingSchema = z.object({
  brandName: z.string().min(1),
  tagline: z.string().default('Sua próxima viagem começa aqui.'),
  primaryColor: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#10243A'),
  secondaryColor: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#173D59'),
  accentColor: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#F28C38'),
  surfaceBgColor: z.string().regex(/^#[0-9A-Fa-f]{6}$/).default('#F5F7FA'),
  logoUrl: z.string().nullable().default(null),
});
export type TenantBranding = z.infer<typeof TenantBrandingSchema>;

export const TenantFeaturesSchema = z.object({
  online_sales: z.boolean().default(true),
  seat_selection: z.boolean().default(true),
  coupons: z.boolean().default(true),
  loyalty: z.boolean().default(false),
  boarding: z.boolean().default(false),
});
export type TenantFeatures = z.infer<typeof TenantFeaturesSchema>;

export const TenantSettingsSchema = z.object({
  tenantId: z.string().uuid(),
  branding: TenantBrandingSchema,
  seatHoldMinutes: z.number().int().min(1).max(60).default(10),
  convenienceFeeCents: z.number().int().min(0).default(0),
  cancellationPolicy: z.object({
    freeCancelHoursBefore: z.number().int().min(0).default(24),
    retentionPercentAfterFreeWindow: z.number().int().min(0).max(100).default(20),
    cutoffHoursBefore: z.number().int().min(0).default(2),
    summaryText: z.string(),
  }),
  features: TenantFeaturesSchema,
  supportWhatsapp: z.string(),
  isDemo: z.boolean().default(false),
});
export type TenantSettings = z.infer<typeof TenantSettingsSchema>;

export const SearchTripsInputSchema = z
  .object({
    tenantSlug: z.string().min(1).default('rotaflow-express'),
    originCity: z.string().min(2, 'Informe a cidade de origem'),
    destinationCity: z.string().min(2, 'Informe a cidade de destino'),
    travelDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Data inválida (YYYY-MM-DD)'),
    passengersCount: z.number().int().min(1).max(8).default(1),
  })
  .refine(
    (data) => data.originCity.trim().toLowerCase() !== data.destinationCity.trim().toLowerCase(),
    {
      message: 'Origem e destino não podem ser iguais.',
      path: ['destinationCity'],
    },
  );
export type SearchTripsInput = z.infer<typeof SearchTripsInputSchema>;

export const TripStopSchema = z.object({
  id: z.string().uuid(),
  stopName: z.string(),
  city: z.string(),
  state: z.string().length(2),
  address: z.string(),
  instructions: z.string().nullable(),
  position: z.number().int(),
  scheduledAt: z.string(),
  allowsBoarding: z.boolean(),
  allowsAlighting: z.boolean(),
});
export type TripStop = z.infer<typeof TripStopSchema>;

export const TripSummarySchema = z.object({
  id: z.string().uuid(),
  tenantId: z.string().uuid(),
  routeName: z.string(),
  originCity: z.string(),
  originState: z.string(),
  destinationCity: z.string(),
  destinationState: z.string(),
  departsAt: z.string(),
  arrivesAt: z.string(),
  durationMinutes: z.number().int().positive(),
  vehicleType: VehicleTypeSchema,
  categoryLabel: z.string(),
  vehicleModel: z.string(),
  amenities: z.array(z.string()),
  baggageAllowance: z.string(),
  basePriceCents: z.number().int().nonnegative(),
  availableSeatsCount: z.number().int().nonnegative(),
  totalSeatsCount: z.number().int().positive(),
  status: TripStatusSchema,
  isBestOption: z.boolean().default(false),
  isDemo: z.boolean().default(false),
});
export type TripSummary = z.infer<typeof TripSummarySchema>;

export const TripDetailsSchema = TripSummarySchema.extend({
  stops: z.array(TripStopSchema),
  cancellationSummary: z.string(),
  boardingInstructions: z.string(),
});
export type TripDetails = z.infer<typeof TripDetailsSchema>;

export const TripSeatSchema = z.object({
  id: z.string().uuid(),
  tripId: z.string().uuid(),
  label: z.string(),
  row: z.number().int().nonnegative(),
  col: z.number().int().nonnegative(),
  deck: z.number().int().min(1).default(1),
  isAccessible: z.boolean().default(false),
  isBlocked: z.boolean().default(false),
  status: SeatStatusSchema,
  heldByCurrentUser: z.boolean().default(false),
  holdExpiresAt: z.string().nullable().default(null),
});
export type TripSeat = z.infer<typeof TripSeatSchema>;

export const HoldSeatsInputSchema = z.object({
  tripId: z.string().uuid(),
  seatIds: z.array(z.string().uuid()).min(1, 'Selecione pelo menos uma poltrona').max(8),
});
export type HoldSeatsInput = z.infer<typeof HoldSeatsInputSchema>;

export const PassengerFormSchema = z.object({
  tripSeatId: z.string().uuid(),
  seatLabel: z.string(),
  fullName: z.string().trim().min(5, 'Informe o nome completo do passageiro'),
  cpf: z.string().refine(isValidCpf, 'CPF inválido'),
  birthDate: z.string().optional(),
  boardingStopId: z.string().uuid(),
  alightingStopId: z.string().uuid(),
});
export type PassengerForm = z.infer<typeof PassengerFormSchema>;

export const CreateReservationInputSchema = z.object({
  tripId: z.string().uuid(),
  holdIds: z.array(z.string().uuid()).min(1),
  passengers: z.array(PassengerFormSchema).min(1),
  couponCode: z.string().trim().optional(),
  idempotencyKey: z.string().min(8),
});
export type CreateReservationInput = z.infer<typeof CreateReservationInputSchema>;

export const RegisterUserSchema = z
  .object({
    fullName: z.string().trim().min(5, 'Informe seu nome completo'),
    cpf: z.string().refine(isValidCpf, 'CPF inválido'),
    email: z.string().trim().email('E-mail inválido'),
    phone: z.string().refine((v) => v.replace(/\D/g, '').length >= 10, 'Telefone com DDD inválido'),
    password: z.string().min(6, 'A senha deve ter pelo menos 6 caracteres'),
    confirmPassword: z.string(),
    acceptedTerms: z.literal(true, {
      errorMap: () => ({ message: 'Você precisa aceitar os Termos de Uso e Política de Privacidade' }),
    }),
  })
  .refine((data) => data.password === data.confirmPassword, {
    message: 'As senhas não conferem',
    path: ['confirmPassword'],
  });
export type RegisterUserInput = z.infer<typeof RegisterUserSchema>;

export const LoginSchema = z.object({
  identifier: z.string().trim().min(4, 'Informe seu e-mail ou telefone'),
  password: z.string().min(1, 'Informe sua senha'),
});
export type LoginInput = z.infer<typeof LoginSchema>;

export const TicketSchema = z.object({
  id: z.string().uuid(),
  tenantId: z.string().uuid(),
  reservationId: z.string().uuid(),
  tripId: z.string().uuid(),
  code: z.string(),
  status: TicketStatusSchema,
  qrToken: z.string(),
  issuedAt: z.string(),
  passengerName: z.string(),
  passengerCpfMasked: z.string(),
  seatLabel: z.string(),
  originCity: z.string(),
  originState: z.string(),
  destinationCity: z.string(),
  destinationState: z.string(),
  departsAt: z.string(),
  arrivesAt: z.string(),
  categoryLabel: z.string(),
  boardingStopName: z.string(),
  paidCents: z.number().int().nonnegative(),
  isDemo: z.boolean().default(false),
});
export type Ticket = z.infer<typeof TicketSchema>;

export const PixPaymentSchema = z.object({
  id: z.string().uuid(),
  reservationId: z.string().uuid(),
  provider: z.string(),
  providerPaymentId: z.string(),
  status: z.enum(['pending', 'paid', 'expired', 'refunded']),
  amountCents: z.number().int().nonnegative(),
  pixQrPayload: z.string(),
  expiresAt: z.string(),
  isDemo: z.boolean().default(false),
});
export type PixPayment = z.infer<typeof PixPaymentSchema>;
