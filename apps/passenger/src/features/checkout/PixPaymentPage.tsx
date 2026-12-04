import React, { useEffect, useState } from 'react';
import { useLocation, useNavigate, useParams } from 'react-router-dom';
import { QRCodeSVG } from 'qrcode.react';
import { Copy, Check, Clock, ShieldCheck } from 'lucide-react';
import { formatCentsBRL, type PixPayment } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { CheckoutStepper } from '../../components/ui/CheckoutStepper';
import { Button } from '../../components/ui/Button';
import { api } from '../../services/api';
import type { ReservationRecord } from '../../services/bookingEngine';

interface PixState {
  reservation: ReservationRecord;
  pixPayment: PixPayment;
}

export function PixPaymentPage() {
  const { reservationId = '' } = useParams();
  const location = useLocation();
  const navigate = useNavigate();
  const state = location.state as PixState | null;

  const [copied, setCopied] = useState(false);
  const [confirming, setConfirming] = useState(false);
  const [secondsLeft, setSecondsLeft] = useState(600);

  const payment = state?.pixPayment;
  const reservation = state?.reservation;

  useEffect(() => {
    if (!payment) return;
    const updateTimer = () => {
      const diff = Math.max(0, Math.floor((new Date(payment.expiresAt).getTime() - Date.now()) / 1000));
      setSecondsLeft(diff);
    };
    updateTimer();
    const id = window.setInterval(updateTimer, 1000);
    return () => window.clearInterval(id);
  }, [payment]);

  if (!payment || !reservation) {
    return (
      <MobileShell>
        <PageHeader title="Pagamento via Pix" />
        <div className="p-6 text-center">
          <p className="text-sm text-ink-secondary">Cobrança Pix não encontrada.</p>
          <Button className="mt-4" onClick={() => navigate('/home')}>
            Voltar ao início
          </Button>
        </div>
      </MobileShell>
    );
  }

  const mins = String(Math.floor(secondsLeft / 60)).padStart(2, '0');
  const secs = String(secondsLeft % 60).padStart(2, '0');

  const handleCopy = async () => {
    await navigator.clipboard?.writeText(payment.pixQrPayload);
    setCopied(true);
    window.setTimeout(() => setCopied(false), 2200);
  };

  const handleSimulateWebhook = async () => {
    setConfirming(true);
    try {
      const result = await api.simulatePixWebhookConfirmation(reservationId, payment.amountCents);
      if (result.status === 'confirmed' || result.status === 'duplicate_ignored') {
        navigate('/checkout/confirmed', {
          replace: true,
          state: { ticket: result.tickets[0] },
        });
      }
    } finally {
      setConfirming(false);
    }
  };

  return (
    <MobileShell className="bg-surface-bg">
      <PageHeader title="Pagamento via Pix" />
      <CheckoutStepper currentStep={4} />

      <div className="px-4 pt-3 pb-10 space-y-4">
        <div className="bg-white rounded-[22px] p-5 shadow-soft border border-slate-100 text-center space-y-4">
          <div className="flex items-center justify-between text-xs">
            <span className="text-ink-secondary font-medium">
              Reserva #{reservation.id.slice(0, 8).toUpperCase()}
            </span>
            <span className="inline-flex items-center gap-1 px-2.5 py-1 rounded-full bg-orange-500/10 text-orange-600 font-bold tabular-nums">
              <Clock className="w-3.5 h-3.5" />
              {mins}:{secs}
            </span>
          </div>

          <div>
            <p className="text-xs text-ink-secondary">Valor total</p>
            <p className="text-3xl font-extrabold text-navy-900 tabular-nums mt-0.5">
              {formatCentsBRL(payment.amountCents)}
            </p>
          </div>

          <div className="inline-flex p-4 rounded-2xl bg-white border-2 border-slate-100 shadow-sm">
            <QRCodeSVG value={payment.pixQrPayload} size={196} level="M" includeMargin={false} />
          </div>

          <div>
            <h1 className="text-base font-bold text-navy-900">Pague escaneando o QR Code</h1>
            <p className="mt-1 text-xs text-ink-secondary max-w-xs mx-auto leading-relaxed">
              Abra o aplicativo do seu banco e escaneie o código ou copie a chave abaixo para concluir o pagamento.
            </p>
          </div>

          <Button type="button" fullWidth onClick={handleCopy}>
            {copied ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
            <span>{copied ? 'Código Pix copiado!' : 'Copiar código Pix'}</span>
          </Button>

          {secondsLeft === 0 ? (
            <div role="alert" className="rounded-xl bg-rose-50 border border-rose-200 p-4 space-y-2.5">
              <p className="text-xs font-bold text-rose-800">O tempo deste Pix expirou.</p>
              <Button variant="outline" fullWidth onClick={() => navigate('/home')}>
                Buscar nova viagem
              </Button>
            </div>
          ) : (
            <div
              role="status"
              className="rounded-xl bg-amber-50 border border-amber-200 px-3.5 py-2.5 text-xs font-semibold text-amber-800 flex items-center justify-center gap-2"
            >
              <span className="w-2 h-2 rounded-full bg-orange-500 animate-ping" />
              <span>Aguardando confirmação do pagamento</span>
            </div>
          )}
        </div>

        {/* Botão explícito de demonstração para validar webhook sem gateway real */}
        {payment.isDemo && (
          <div className="bg-navy-900 text-white rounded-2xl p-4 space-y-2.5">
            <p className="text-xs font-semibold flex items-center gap-1.5 text-orange-500">
              <ShieldCheck className="w-4 h-4" />
              <span>Simulador de Webhook Pix (Modo Demonstração)</span>
            </p>
            <p className="text-[11px] text-slate-300 leading-relaxed">
              Em produção, o servidor aguarda o webhook assinado do gateway. No protótipo, você pode disparar a confirmação server-side agora:
            </p>
            <Button variant="primary" fullWidth loading={confirming} onClick={handleSimulateWebhook}>
              Simular confirmação Pix agora
            </Button>
          </div>
        )}

        <p className="text-center text-xs text-ink-secondary flex items-center justify-center gap-1.5">
          <ShieldCheck className="w-4 h-4 text-navy-900" />
          <span>Seu pagamento é processado em ambiente seguro.</span>
        </p>
      </div>
    </MobileShell>
  );
}
