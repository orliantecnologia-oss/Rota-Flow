import React, { useMemo, useState } from 'react';
import { useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Accessibility, ArrowRight, Clock, Lock } from 'lucide-react';
import { formatCentsBRL, formatDateSP, formatTimeSP, type TripSeat } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { CheckoutStepper } from '../../components/ui/CheckoutStepper';
import { Button } from '../../components/ui/Button';
import { api } from '../../services/api';
import { useAuth } from '../../services/authContext';

export function SeatMapPage() {
  const { tripId = '' } = useParams();
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const { user, loginAsDemo } = useAuth();

  const maxSeats = Math.max(1, Number(searchParams.get('passengers') ?? 1));
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const { data: trip } = useQuery({
    queryKey: ['trip', tripId],
    queryFn: () => api.getTripDetails(tripId),
    enabled: Boolean(tripId),
  });

  const {
    data: seats = [],
    isLoading,
    refetch,
  } = useQuery({
    queryKey: ['seat-map', tripId, user?.id ?? null],
    queryFn: () => api.getSeatMap(tripId, user?.id ?? null),
    enabled: Boolean(tripId),
  });

  const rows = useMemo(() => {
    const grouped = new Map<number, TripSeat[]>();
    for (const s of seats) {
      const list = grouped.get(s.row) ?? [];
      list.push(s);
      grouped.set(s.row, list);
    }
    return Array.from(grouped.entries()).sort((a, b) => a[0] - b[0]);
  }, [seats]);

  const toggleSeat = (seat: TripSeat) => {
    setErrorMsg(null);
    if (seat.status === 'sold' || seat.status === 'blocked' || (seat.status === 'held' && !seat.heldByCurrentUser)) {
      return;
    }
    setSelectedIds((prev) => {
      if (prev.includes(seat.id)) return prev.filter((id) => id !== seat.id);
      if (prev.length >= maxSeats) {
        return [...prev.slice(1), seat.id];
      }
      return [...prev, seat.id];
    });
  };

  const handleContinue = async () => {
    if (selectedIds.length === 0) return;
    setErrorMsg(null);
    setSubmitting(true);
    try {
      let activeUser = user;
      if (!activeUser) {
        loginAsDemo();
        activeUser = { id: '22222222-2222-4222-8222-222222222221' } as typeof user;
      }
      const userId = activeUser?.id ?? '22222222-2222-4222-8222-222222222221';
      const hold = await api.holdSeats(tripId, selectedIds, userId);
      const selectedSeats = seats.filter((s) => selectedIds.includes(s.id));
      navigate(`/checkout/passengers`, {
        state: {
          tripId,
          holdIds: hold.holdIds,
          holdExpiresAt: hold.expiresAt,
          selectedSeats,
        },
      });
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Poltrona indisponível. Atualizando mapa...');
      await refetch();
      setSelectedIds([]);
    } finally {
      setSubmitting(false);
    }
  };

  const totalCents = (trip?.basePriceCents ?? 0) * selectedIds.length;
  const selectedLabels = seats
    .filter((s) => selectedIds.includes(s.id))
    .map((s) => s.label)
    .join(', ');
  const maxCol = seats.some((s) => s.col === 4) ? 4 : 3;

  return (
    <MobileShell className="bg-surface-bg">
      <PageHeader title="Escolha sua poltrona" subtitle="Selecione onde deseja viajar" />
      <CheckoutStepper currentStep={1} />

      <div className="px-4 pt-3 pb-36 space-y-4">
        {trip && (
          <div className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 flex items-center justify-between text-xs">
            <div>
              <p className="font-bold text-navy-900">
                {trip.originCity} &rarr; {trip.destinationCity}
              </p>
              <p className="text-ink-secondary tabular-nums">
                {formatDateSP(trip.departsAt)} às {formatTimeSP(trip.departsAt)} • {trip.categoryLabel}
              </p>
            </div>
            <span className="px-2.5 py-1 rounded-full bg-orange-500/10 text-orange-600 font-bold tabular-nums">
              {selectedIds.length}/{maxSeats}
            </span>
          </div>
        )}

        {/* Legend */}
        <div className="bg-white rounded-2xl p-3 shadow-soft border border-slate-100 flex flex-wrap items-center justify-center gap-3 text-[11px] font-medium text-navy-900">
          <span className="inline-flex items-center gap-1.5">
            <span className="w-4 h-4 rounded bg-sky-100 border border-sky-400" />
            Disponível
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="w-4 h-4 rounded bg-orange-500" />
            Selecionada
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="w-4 h-4 rounded bg-slate-200 border border-slate-300" />
            Ocupada
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="w-4 h-4 rounded bg-slate-600" />
            Bloqueada
          </span>
          <span className="inline-flex items-center gap-1.5">
            <Accessibility className="w-3.5 h-3.5 text-navy-900" />
            Acessível
          </span>
        </div>

        {errorMsg && (
          <div role="alert" className="rounded-xl bg-rose-50 border border-rose-200 px-3.5 py-2.5 text-xs text-rose-700 font-medium">
            {errorMsg}
          </div>
        )}

        {/* Vehicle Interior Seat Map */}
        <div className="bg-white rounded-[28px] p-5 shadow-soft border-2 border-slate-200/80 max-w-[330px] mx-auto">
          {/* Driver Cabin */}
          <div className="flex items-center justify-between pb-4 mb-4 border-b-2 border-dashed border-slate-200">
            <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-xl bg-navy-900 text-white text-[11px] font-bold">
              <span className="w-2 h-2 rounded-full bg-orange-500" />
              <span>MOTORISTA</span>
            </div>
            <span className="text-[11px] font-semibold text-ink-secondary">Frente</span>
          </div>

          {isLoading ? (
            <div className="h-64 flex items-center justify-center text-xs text-ink-secondary">
              Carregando mapa de poltronas...
            </div>
          ) : (
            <div className="space-y-2.5">
              {rows.map(([rowNum, rowSeats]) => (
                <div
                  key={rowNum}
                  className="grid items-center gap-2"
                  style={{
                    gridTemplateColumns:
                      maxCol === 4 ? 'repeat(2, 1fr) 24px repeat(2, 1fr)' : 'repeat(2, 1fr) 28px 1fr',
                  }}
                >
                  {(maxCol === 4 ? [0, 1, 2, 3, 4] : [0, 1, 2, 3]).map((colIndex) => {
                    if (colIndex === 2) {
                      return (
                        <div key={`aisle-${rowNum}`} className="flex justify-center text-[10px] text-slate-300">
                          •
                        </div>
                      );
                    }
                    const seat = rowSeats.find((s) => s.col === colIndex);
                    if (!seat) return <div key={`empty-${rowNum}-${colIndex}`} />;

                    const isSelected = selectedIds.includes(seat.id);
                    const isTaken =
                      seat.status === 'sold' || (seat.status === 'held' && !seat.heldByCurrentUser);
                    const isBlocked = seat.status === 'blocked';

                    let seatClasses =
                      'bg-sky-50 border-sky-400 text-navy-900 hover:bg-sky-100 active:scale-95';
                    if (isSelected) {
                      seatClasses = 'bg-orange-500 border-orange-600 text-white shadow-cta scale-[1.03]';
                    } else if (isBlocked) {
                      seatClasses = 'bg-slate-600 border-slate-700 text-white cursor-not-allowed opacity-80';
                    } else if (isTaken) {
                      seatClasses = 'bg-slate-200 border-slate-300 text-slate-400 cursor-not-allowed';
                    }

                    return (
                      <button
                        key={seat.id}
                        type="button"
                        disabled={isTaken || isBlocked}
                        onClick={() => toggleSeat(seat)}
                        aria-label={`Poltrona ${seat.label}${seat.isAccessible ? ' acessível' : ''}${
                          isSelected ? ' selecionada' : isTaken ? ' ocupada' : isBlocked ? ' bloqueada' : ' disponível'
                        }`}
                        aria-pressed={isSelected}
                        className={`relative h-12 rounded-xl border-2 font-bold text-xs tabular-nums flex flex-col items-center justify-center transition ${seatClasses}`}
                      >
                        <span>{seat.label}</span>
                        {seat.isAccessible && !isBlocked && (
                          <Accessibility className="w-3 h-3 opacity-80" aria-hidden="true" />
                        )}
                        {isBlocked && <Lock className="w-3 h-3" aria-hidden="true" />}
                      </button>
                    );
                  })}
                </div>
              ))}
            </div>
          )}
        </div>

        <p className="text-center text-[11px] text-ink-secondary flex items-center justify-center gap-1.5">
          <Clock className="w-3.5 h-3.5 text-orange-500" />
          <span>As poltronas selecionadas ficam reservadas por 10 minutos durante a compra.</span>
        </p>
      </div>

      {/* Sticky Footer */}
      <footer className="fixed bottom-0 inset-x-0 z-30 flex justify-center">
        <div className="w-full max-w-md bg-white border-t border-slate-200 px-4 py-3 flex items-center justify-between gap-3 pb-[calc(12px+env(safe-area-inset-bottom))]">
          <div>
            <p className="text-[10px] text-ink-secondary">
              {selectedIds.length} {selectedIds.length === 1 ? 'poltrona' : 'poltronas'}
              {selectedLabels ? ` (${selectedLabels})` : ''}
            </p>
            <p className="text-xl font-extrabold text-navy-900 tabular-nums leading-none">
              {formatCentsBRL(totalCents)}
            </p>
          </div>
          <Button
            className="flex-1"
            disabled={selectedIds.length === 0}
            loading={submitting}
            onClick={handleContinue}
          >
            <span>Continuar</span>
            <ArrowRight className="w-4 h-4" />
          </Button>
        </div>
      </footer>
    </MobileShell>
  );
}
