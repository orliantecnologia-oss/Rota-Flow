import { describe, expect, it } from 'vitest';
import { getSaoPauloDateKey } from '@rotaflow/shared';
import { BookingEngine } from '../services/bookingEngine';

describe('BookingEngine — Concorrência, Expiração, Idempotência e Cancelamento', () => {
  it('50 requisições simultâneas pela mesma poltrona resultam em exatamente 1 sucesso', async () => {
    const engine = new BookingEngine();
    const tomorrow = getSaoPauloDateKey(new Date(Date.now() + 86_400_000).toISOString());
    const trips = engine.searchTrips({
      tenantSlug: 'rotaflow-express',
      originCity: 'Itaperuna',
      destinationCity: 'Rio de Janeiro',
      travelDate: tomorrow,
      passengersCount: 1,
    });
    expect(trips.length).toBeGreaterThan(0);

    const trip = trips[0]!;
    const availableSeat = engine
      .getSeatMap(trip.id, null)
      .find((s) => s.status === 'available');
    expect(availableSeat).toBeDefined();

    const results = await Promise.allSettled(
      Array.from({ length: 50 }, (_, idx) =>
        Promise.resolve().then(() =>
          engine.holdSeats(trip.id, [availableSeat!.id], `user-${idx}`),
        ),
      ),
    );

    const successes = results.filter((r) => r.status === 'fulfilled');
    const failures = results.filter((r) => r.status === 'rejected');
    expect(successes).toHaveLength(1);
    expect(failures).toHaveLength(49);
  });

  it('hold expira automaticamente após seat_hold_minutes e libera a poltrona', () => {
    const engine = new BookingEngine();
    const now = Date.now();
    const tomorrow = getSaoPauloDateKey(new Date(now + 86_400_000).toISOString());
    const trip = engine.searchTrips(
      {
        tenantSlug: 'rotaflow-express',
        originCity: 'Itaperuna',
        destinationCity: 'Rio de Janeiro',
        travelDate: tomorrow,
        passengersCount: 1,
      },
      now,
    )[0]!;

    const seat = engine.getSeatMap(trip.id, null, now).find((s) => s.status === 'available')!;
    engine.holdSeats(trip.id, [seat.id], 'user-a', now);

    // Durante o hold, outro usuário vê como held
    const during = engine.getSeatMap(trip.id, 'user-b', now + 60_000).find((s) => s.id === seat.id)!;
    expect(during.status).toBe('held');

    // Após 11 minutos, expira e volta a ficar available
    const afterExpiry = engine
      .getSeatMap(trip.id, 'user-b', now + 11 * 60_000)
      .find((s) => s.id === seat.id)!;
    expect(afterExpiry.status).toBe('available');
  });

  it('webhook repetido é idempotente e não duplica bilhete; valor divergente é rejeitado', () => {
    const engine = new BookingEngine();
    const now = Date.now();
    const tomorrow = getSaoPauloDateKey(new Date(now + 86_400_000).toISOString());
    const trip = engine.searchTrips(
      {
        tenantSlug: 'rotaflow-express',
        originCity: 'Itaperuna',
        destinationCity: 'Rio de Janeiro',
        travelDate: tomorrow,
        passengersCount: 1,
      },
      now,
    )[0]!;
    const details = engine.getTripDetails(trip.id, now)!;
    const seat = engine.getSeatMap(trip.id, null, now).find((s) => s.status === 'available')!;
    const hold = engine.holdSeats(trip.id, [seat.id], 'user-1', now);

    const reservation = engine.createReservation(
      {
        tripId: trip.id,
        holdIds: hold.holdIds,
        passengers: [
          {
            tripSeatId: seat.id,
            seatLabel: seat.label,
            fullName: 'Maria Silva',
            cpf: '52998224725',
            boardingStopId: details.stops[0]!.id,
            alightingStopId: details.stops[1]!.id,
          },
        ],
        idempotencyKey: 'idem-key-001',
      },
      'user-1',
      now,
    );

    expect(() =>
      engine.processPixWebhook({
        eventId: 'evt-bad-amount',
        reservationId: reservation.id,
        amountCents: 100,
        nowMs: now,
      }),
    ).toThrow();

    const first = engine.processPixWebhook({
      eventId: 'evt-ok-1',
      reservationId: reservation.id,
      amountCents: reservation.totalCents,
      nowMs: now,
    });
    expect(first.status).toBe('confirmed');
    expect(first.tickets).toHaveLength(1);

    const duplicate = engine.processPixWebhook({
      eventId: 'evt-ok-1',
      reservationId: reservation.id,
      amountCents: reservation.totalCents,
      nowMs: now,
    });
    expect(duplicate.status).toBe('duplicate_ignored');
    expect(duplicate.tickets).toHaveLength(1);
  });

  it('pagamento tardio quando poltrona já foi vendida marca needs_resolution sem emitir bilhete duplicado', () => {
    const engine = new BookingEngine();
    const now = Date.now();
    const tomorrow = getSaoPauloDateKey(new Date(now + 86_400_000).toISOString());
    const trip = engine.searchTrips(
      {
        tenantSlug: 'rotaflow-express',
        originCity: 'Itaperuna',
        destinationCity: 'Rio de Janeiro',
        travelDate: tomorrow,
        passengersCount: 1,
      },
      now,
    )[0]!;
    const details = engine.getTripDetails(trip.id, now)!;
    const seat = engine.getSeatMap(trip.id, null, now).find((s) => s.status === 'available')!;

    // Usuário A cria reserva e deixa o hold expirar
    const holdA = engine.holdSeats(trip.id, [seat.id], 'user-a', now);
    const resA = engine.createReservation(
      {
        tripId: trip.id,
        holdIds: holdA.holdIds,
        passengers: [
          {
            tripSeatId: seat.id,
            seatLabel: seat.label,
            fullName: 'Passageiro A',
            cpf: '52998224725',
            boardingStopId: details.stops[0]!.id,
            alightingStopId: details.stops[1]!.id,
          },
        ],
        idempotencyKey: 'idem-a',
      },
      'user-a',
      now,
    );

    // 11 minutos depois, Usuário B compra a mesma poltrona legitimamente
    const later = now + 11 * 60_000;
    const holdB = engine.holdSeats(trip.id, [seat.id], 'user-b', later);
    const resB = engine.createReservation(
      {
        tripId: trip.id,
        holdIds: holdB.holdIds,
        passengers: [
          {
            tripSeatId: seat.id,
            seatLabel: seat.label,
            fullName: 'Passageiro B',
            cpf: '52998224725',
            boardingStopId: details.stops[0]!.id,
            alightingStopId: details.stops[1]!.id,
          },
        ],
        idempotencyKey: 'idem-b',
      },
      'user-b',
      later,
    );
    const confB = engine.processPixWebhook({
      eventId: 'evt-b',
      reservationId: resB.id,
      amountCents: resB.totalCents,
      nowMs: later,
    });
    expect(confB.status).toBe('confirmed');

    // Webhook tardio do Usuário A chega depois
    const lateA = engine.processPixWebhook({
      eventId: 'evt-a-late',
      reservationId: resA.id,
      amountCents: resA.totalCents,
      nowMs: later + 5_000,
    });
    expect(lateA.status).toBe('needs_resolution');
    expect(lateA.tickets).toHaveLength(0);
    expect(engine.getReservation(resA.id)?.status).toBe('needs_resolution');
  });
});
