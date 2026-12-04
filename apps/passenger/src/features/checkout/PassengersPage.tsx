import React, { useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { ArrowRight, User, CreditCard, Armchair } from 'lucide-react';
import {
  formatCentsBRL,
  formatCpf,
  formatDateSP,
  isValidCpf,
  type PassengerForm,
  type TripSeat,
} from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { CheckoutStepper } from '../../components/ui/CheckoutStepper';
import { HoldCountdownBadge } from '../../components/ui/HoldCountdownBadge';
import { Button } from '../../components/ui/Button';
import { api } from '../../services/api';
import { useAuth } from '../../services/authContext';

interface LocationState {
  tripId: string;
  holdIds: string[];
  holdExpiresAt: string;
  selectedSeats: TripSeat[];
}

export function PassengersPage() {
  const location = useLocation();
  const navigate = useNavigate();
  const { user } = useAuth();
  const state = location.state as LocationState | null;

  const { data: trip } = useQuery({
    queryKey: ['trip', state?.tripId ?? ''],
    queryFn: () => api.getTripDetails(state!.tripId),
    enabled: Boolean(state?.tripId),
  });

  const [sameAsBuyer, setSameAsBuyer] = useState(true);
  const [forms, setForms] = useState<Array<{ fullName: string; cpf: string; birthDate: string }>>(() =>
    (state?.selectedSeats ?? []).map((_, idx) => ({
      fullName: idx === 0 && user ? user.fullName : '',
      cpf: idx === 0 && user ? formatCpf(user.cpf) : '',
      birthDate: idx === 0 && user?.birthDate ? user.birthDate : '',
    })),
  );
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  if (!state || !state.selectedSeats.length) {
    return (
      <MobileShell>
        <PageHeader title="Quem vai viajar?" />
        <div className="p-6 text-center">
          <p className="text-sm text-ink-secondary">Nenhuma poltrona selecionada.</p>
          <Button className="mt-4" onClick={() => navigate('/home')}>
            Voltar ao início
          </Button>
        </div>
      </MobileShell>
    );
  }

  const toggleSameAsBuyer = (checked: boolean) => {
    setSameAsBuyer(checked);
    if (checked && user) {
      setForms((prev) =>
        prev.map((item, idx) =>
          idx === 0 ? { ...item, fullName: user.fullName, cpf: formatCpf(user.cpf) } : item,
        ),
      );
    }
  };

  const updateField = (idx: number, key: 'fullName' | 'cpf' | 'birthDate', value: string) => {
    setForms((prev) =>
      prev.map((item, i) =>
        i === idx ? { ...item, [key]: key === 'cpf' ? formatCpf(value) : value } : item,
      ),
    );
  };

  const handleContinue = (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg(null);

    const boardingStopId = trip?.stops[0]?.id ?? crypto.randomUUID();
    const alightingStopId = trip?.stops[trip.stops.length - 1]?.id ?? crypto.randomUUID();

    const passengers: PassengerForm[] = [];
    for (let i = 0; i < state.selectedSeats.length; i++) {
      const seat = state.selectedSeats[i]!;
      const f = forms[i]!;
      if (f.fullName.trim().length < 5) {
        setErrorMsg(`Informe o nome completo do passageiro da poltrona ${seat.label}.`);
        return;
      }
      if (!isValidCpf(f.cpf)) {
        setErrorMsg(`CPF inválido para o passageiro da poltrona ${seat.label}.`);
        return;
      }
      passengers.push({
        tripSeatId: seat.id,
        seatLabel: seat.label,
        fullName: f.fullName.trim(),
        cpf: f.cpf,
        birthDate: f.birthDate || undefined,
        boardingStopId,
        alightingStopId,
      });
    }

    navigate('/checkout/summary', {
      state: {
        ...state,
        passengers,
      },
    });
  };

  const totalCents = (trip?.basePriceCents ?? 0) * state.selectedSeats.length;

  return (
    <MobileShell className="bg-surface-bg">
      <PageHeader title="Quem vai viajar?" subtitle="Preencha os dados de cada passageiro" />
      <CheckoutStepper currentStep={2} />

      <form onSubmit={handleContinue} className="px-4 pt-3 pb-28 space-y-4">
        <div className="flex justify-center">
          <HoldCountdownBadge expiresAt={state.holdExpiresAt} />
        </div>
        {trip && (
          <div className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 text-xs">
            <p className="font-bold text-navy-900">
              {trip.originCity} &rarr; {trip.destinationCity}
            </p>
            <p className="text-ink-secondary mt-0.5 tabular-nums">
              {formatDateSP(trip.departsAt)} • Poltronas:{' '}
              <strong className="text-navy-900">
                {state.selectedSeats.map((s) => s.label).join(', ')}
              </strong>
            </p>
          </div>
        )}

        <label className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 flex items-center gap-3 cursor-pointer">
          <input
            type="checkbox"
            checked={sameAsBuyer}
            onChange={(e) => toggleSameAsBuyer(e.target.checked)}
            className="w-5 h-5 rounded border-slate-300 text-orange-500 focus:ring-orange-500"
          />
          <span className="text-xs font-semibold text-navy-900">
            Os dados do comprador são os mesmos do 1º passageiro.
          </span>
        </label>

        {errorMsg && (
          <div role="alert" className="rounded-xl bg-rose-50 border border-rose-200 px-3.5 py-2.5 text-xs text-rose-700">
            {errorMsg}
          </div>
        )}

        {state.selectedSeats.map((seat, idx) => (
          <section key={seat.id} className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-3">
            <div className="flex items-center justify-between">
              <h2 className="text-sm font-bold text-navy-900">Passageiro {idx + 1}</h2>
              <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-orange-500/10 text-orange-600 text-xs font-bold">
                <Armchair className="w-3.5 h-3.5" />
                Poltrona {seat.label}
              </span>
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-ink-secondary mb-1">
                Nome completo
              </label>
              <div className="relative">
                <User className="w-4 h-4 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  required
                  value={forms[idx]?.fullName ?? ''}
                  onChange={(e) => updateField(idx, 'fullName', e.target.value)}
                  placeholder="Nome igual ao documento com foto"
                  className="w-full min-h-[46px] pl-10 pr-3 rounded-xl bg-surface-bg border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-orange-500"
                />
              </div>
            </div>

            <div>
              <label className="block text-[11px] font-semibold text-ink-secondary mb-1">CPF</label>
              <div className="relative">
                <CreditCard className="w-4 h-4 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  inputMode="numeric"
                  required
                  value={forms[idx]?.cpf ?? ''}
                  onChange={(e) => updateField(idx, 'cpf', e.target.value)}
                  placeholder="000.000.000-00"
                  className="w-full min-h-[46px] pl-10 pr-3 rounded-xl bg-surface-bg border border-slate-200 text-sm tabular-nums focus:outline-none focus:ring-2 focus:ring-orange-500"
                />
              </div>
            </div>
          </section>
        ))}

        <footer className="fixed bottom-0 inset-x-0 z-30 flex justify-center">
          <div className="w-full max-w-md bg-white border-t border-slate-200 px-4 py-3 flex items-center justify-between gap-3 pb-[calc(12px+env(safe-area-inset-bottom))]">
            <div>
              <p className="text-[10px] text-ink-secondary">Subtotal</p>
              <p className="text-xl font-extrabold text-navy-900 tabular-nums leading-none">
                {formatCentsBRL(totalCents)}
              </p>
            </div>
            <Button type="submit" className="flex-1">
              <span>Continuar</span>
              <ArrowRight className="w-4 h-4" />
            </Button>
          </div>
        </footer>
      </form>
    </MobileShell>
  );
}
