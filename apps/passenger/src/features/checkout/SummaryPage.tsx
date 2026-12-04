import React, { useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Tag, ArrowRight, CheckCircle2 } from 'lucide-react';
import {
  formatCentsBRL,
  formatDateSP,
  formatTimeSP,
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

interface SummaryState {
  tripId: string;
  holdIds: string[];
  holdExpiresAt: string;
  selectedSeats: TripSeat[];
  passengers: PassengerForm[];
}

export function SummaryPage() {
  const location = useLocation();
  const navigate = useNavigate();
  const { user, loginAsDemo } = useAuth();
  const state = location.state as SummaryState | null;

  const [couponInput, setCouponInput] = useState('');
  const [appliedCoupon, setAppliedCoupon] = useState<string | undefined>(undefined);
  const [discountCents, setDiscountCents] = useState(0);
  const [couponMessage, setCouponMessage] = useState<string | null>(null);
  const [acceptedRules, setAcceptedRules] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const { data: trip } = useQuery({
    queryKey: ['trip', state?.tripId ?? ''],
    queryFn: () => api.getTripDetails(state!.tripId),
    enabled: Boolean(state?.tripId),
  });

  if (!state || !trip) {
    return (
      <MobileShell>
        <PageHeader title="Revise sua viagem" />
        <div className="p-6 text-center">
          <p className="text-sm text-ink-secondary">Carregando resumo da compra...</p>
        </div>
      </MobileShell>
    );
  }

  const subtotalCents = trip.basePriceCents * state.passengers.length;
  const totalCents = Math.max(0, subtotalCents - discountCents);

  const handleApplyCoupon = async (overrideCode?: string) => {
    const codeToTest = (overrideCode ?? couponInput).trim();
    if (!codeToTest) {
      setCouponMessage('Digite um código de cupom antes de aplicar.');
      return;
    }
    const res = await api.applyCoupon(codeToTest, subtotalCents);
    setCouponMessage(res.message);
    if (res.valid) {
      setDiscountCents(res.discountCents);
      setAppliedCoupon(codeToTest.toUpperCase());
      setCouponInput(codeToTest.toUpperCase());
    } else {
      setDiscountCents(0);
      setAppliedCoupon(undefined);
    }
  };

  const handleGoToPix = async () => {
    if (!acceptedRules) {
      setErrorMsg('Confirme que leu as condições da viagem antes de continuar.');
      return;
    }
    setErrorMsg(null);
    setSubmitting(true);
    try {
      if (!user) loginAsDemo();
      const userId = user?.id ?? '22222222-2222-4222-8222-222222222221';
      const reservation = await api.createReservation(
        {
          tripId: trip.id,
          holdIds: state.holdIds,
          passengers: state.passengers,
          couponCode: appliedCoupon,
          idempotencyKey: `${trip.id}-${state.holdIds.join('-')}`,
        },
        userId,
      );
      const pixPayment = await api.createPixPayment(reservation.id, userId);
      navigate(`/checkout/pix/${reservation.id}`, {
        state: { reservation, pixPayment },
      });
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Erro ao criar reserva.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <MobileShell className="bg-surface-bg">
      <PageHeader title="Revise sua viagem" />
      <CheckoutStepper currentStep={3} />

      <div className="px-4 pt-3 pb-28 space-y-4">
        <div className="flex justify-center">
          <HoldCountdownBadge expiresAt={state.holdExpiresAt} />
        </div>
        {/* Trip Card */}
        <div className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-2">
          <p className="text-sm font-extrabold text-navy-900">
            {trip.originCity} &rarr; {trip.destinationCity}
          </p>
          <p className="text-xs text-ink-secondary tabular-nums">
            {formatDateSP(trip.departsAt)} às {formatTimeSP(trip.departsAt)} • {trip.categoryLabel}
          </p>
          <div className="pt-2 border-t border-slate-100 space-y-1">
            {state.passengers.map((p) => (
              <div key={p.tripSeatId} className="flex items-center justify-between text-xs">
                <span className="font-medium text-navy-900">{p.fullName}</span>
                <span className="font-bold text-orange-500">Poltrona {p.seatLabel}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Coupon */}
        <div className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-2.5">
          <label htmlFor="coupon-input" className="text-xs font-bold text-navy-900 flex items-center gap-1.5">
            <Tag className="w-4 h-4 text-orange-500" />
            <span>Tem um cupom de desconto? (Ex.: ROTA10)</span>
          </label>
          <div className="flex gap-2">
            <input
              id="coupon-input"
              type="text"
              value={couponInput}
              onChange={(e) => setCouponInput(e.target.value.toUpperCase())}
              placeholder="Digite seu cupom"
              className="flex-1 min-h-[44px] px-3.5 rounded-xl bg-surface-bg border border-slate-200 text-sm uppercase focus:outline-none focus:ring-2 focus:ring-orange-500"
            />
            <Button type="button" variant="secondary" onClick={() => handleApplyCoupon()}>
              Aplicar
            </Button>
          </div>
          <div className="flex items-center gap-2 text-[11px] text-ink-secondary">
            <span>Sugestão demo:</span>
            <button
              type="button"
              onClick={() => handleApplyCoupon('ROTA10')}
              className="px-2 py-0.5 rounded-md bg-orange-500/10 text-orange-600 font-bold hover:bg-orange-500/20"
            >
              ROTA10 (10% off)
            </button>
          </div>
          {couponMessage && (
            <p className={`text-xs font-medium ${discountCents > 0 ? 'text-emerald-700' : 'text-rose-600'}`}>
              {couponMessage}
            </p>
          )}
        </div>

        {/* Financial Breakdown */}
        <div className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-2.5 text-xs">
          <h2 className="text-sm font-bold text-navy-900">Resumo financeiro</h2>
          <div className="flex justify-between text-ink-secondary tabular-nums">
            <span>
              Passagem ({state.passengers.length}x {formatCentsBRL(trip.basePriceCents)})
            </span>
            <span>{formatCentsBRL(subtotalCents)}</span>
          </div>
          <div className="flex justify-between text-ink-secondary tabular-nums">
            <span>Taxa de conveniência</span>
            <span>{formatCentsBRL(0)}</span>
          </div>
          {discountCents > 0 && (
            <div className="flex justify-between text-emerald-700 font-semibold tabular-nums">
              <span>Desconto ({appliedCoupon})</span>
              <span>-{formatCentsBRL(discountCents)}</span>
            </div>
          )}
          <div className="pt-2.5 border-t border-slate-100 flex justify-between items-baseline">
            <span className="text-sm font-bold text-navy-900">Total</span>
            <span className="text-xl font-extrabold text-navy-900 tabular-nums">
              {formatCentsBRL(totalCents)}
            </span>
          </div>
        </div>

        <label className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 flex items-start gap-2.5 cursor-pointer">
          <input
            type="checkbox"
            checked={acceptedRules}
            onChange={(e) => setAcceptedRules(e.target.checked)}
            className="mt-0.5 w-5 h-5 rounded border-slate-300 text-orange-500 focus:ring-orange-500"
          />
          <span className="text-xs text-ink-secondary leading-relaxed">
            Li e concordo com a política de cancelamento e regras de embarque da transportadora.
          </span>
        </label>

        {errorMsg && (
          <div role="alert" className="rounded-xl bg-rose-50 border border-rose-200 px-3.5 py-2.5 text-xs text-rose-700">
            {errorMsg}
          </div>
        )}
      </div>

      <footer className="fixed bottom-0 inset-x-0 z-30 flex justify-center">
        <div className="w-full max-w-md bg-white border-t border-slate-200 px-4 py-3 flex items-center justify-between gap-3 pb-[calc(12px+env(safe-area-inset-bottom))]">
          <div>
            <p className="text-[10px] text-ink-secondary">Total a pagar</p>
            <p className="text-xl font-extrabold text-navy-900 tabular-nums leading-none">
              {formatCentsBRL(totalCents)}
            </p>
          </div>
          <Button className="flex-1" loading={submitting} onClick={handleGoToPix}>
            <span>Ir para pagamento</span>
            <ArrowRight className="w-4 h-4" />
          </Button>
        </div>
      </footer>
    </MobileShell>
  );
}
