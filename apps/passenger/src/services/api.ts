import type {
  CreateReservationInput,
  PixPayment,
  SearchTripsInput,
  TenantSettings,
  Ticket,
  TripDetails,
  TripSeat,
  TripSummary,
} from '@rotaflow/shared';
import { demoBookingEngine, type DemoUser, type ReservationRecord } from './bookingEngine';

/**
 * Camada de serviços estável (Seção 5.3 e 11 de docs/SPEC.md).
 * O frontend nunca consulta tabelas diretamente.
 */
export const api = {
  async getTenantSettings(): Promise<TenantSettings> {
    return demoBookingEngine.getTenantSettings();
  },

  async getCities(): Promise<string[]> {
    return demoBookingEngine.getCities();
  },

  async searchTrips(params: SearchTripsInput): Promise<TripSummary[]> {
    return demoBookingEngine.searchTrips(params);
  },

  async getTripDetails(tripId: string): Promise<TripDetails | null> {
    return demoBookingEngine.getTripDetails(tripId);
  },

  async getSeatMap(tripId: string, userId: string | null): Promise<TripSeat[]> {
    return demoBookingEngine.getSeatMap(tripId, userId);
  },

  async holdSeats(tripId: string, seatIds: string[], userId: string): Promise<{ holdIds: string[]; expiresAt: string }> {
    return demoBookingEngine.holdSeats(tripId, seatIds, userId);
  },

  async releaseHold(tripId: string, userId: string): Promise<void> {
    demoBookingEngine.releaseHold(tripId, userId);
  },

  async applyCoupon(code: string, subtotalCents: number) {
    return demoBookingEngine.validateCoupon(code, subtotalCents);
  },

  async createReservation(input: CreateReservationInput, userId: string): Promise<ReservationRecord> {
    return demoBookingEngine.createReservation(input, userId);
  },

  async createPixPayment(reservationId: string, userId: string): Promise<PixPayment> {
    return demoBookingEngine.createPixPayment(reservationId, userId);
  },

  async simulatePixWebhookConfirmation(reservationId: string, amountCents: number) {
    return demoBookingEngine.processPixWebhook({
      eventId: `evt_${reservationId}_${Date.now()}`,
      reservationId,
      amountCents,
    });
  },

  async getReservation(reservationId: string): Promise<ReservationRecord | null> {
    return demoBookingEngine.getReservation(reservationId);
  },

  async listMyTickets(): Promise<Ticket[]> {
    return demoBookingEngine.listMyTickets();
  },

  async getTicket(ticketId: string): Promise<Ticket | null> {
    return demoBookingEngine.getTicket(ticketId);
  },

  async getCancellationQuote(ticketId: string) {
    return demoBookingEngine.getCancellationQuote(ticketId);
  },

  async requestCancellation(ticketId: string, userId: string) {
    return demoBookingEngine.requestCancellation(ticketId, userId);
  },

  async register(data: { fullName: string; cpf: string; email: string; phone: string }): Promise<DemoUser> {
    return demoBookingEngine.registerUser(data);
  },
};
