import React, { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { AlertCircle } from 'lucide-react';
import { formatCentsBRL, formatDateSP, formatTimeSP } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { Button } from '../../components/ui/Button';
import { api } from '../../services/api';
import { useAuth } from '../../services/authContext';

export function CancellationPage() {
  const { ticketId = '' } = useParams();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const { user } = useAuth();
  const [submitting, setSubmitting] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const { data: ticket } = useQuery({
    queryKey: ['ticket', ticketId],
    queryFn: () => api.getTicket(ticketId),
    enabled: Boolean(ticketId),
  });

  const { data: quote } = useQuery({
    queryKey: ['cancellation-quote', ticketId],
    queryFn: () => api.getCancellationQuote(ticketId),
    enabled: Boolean(ticketId),
  });

  if (!ticket || !quote) {
    return (
      <MobileShell>
        <PageHeader title="Cancelar viagem" />
        <div className="p-6 text-center text-xs text-ink-secondary">Carregando condições...</div>
      </MobileShell>
    );
  }

  const handleConfirm = async () => {
    setSubmitting(true);
    setErrorMsg(null);
    try {
      await api.requestCancellation(ticket.id, user?.id ?? '22222222-2222-4222-8222-222222222221');
      await queryClient.invalidateQueries({ queryKey: ['my-tickets'] });
      await queryClient.invalidateQueries({ queryKey: ['ticket', ticket.id] });
      navigate('/my-trips', { replace: true });
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Não foi possível cancelar.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <MobileShell className="bg-surface-bg">
      <PageHeader title="Cancelar viagem" />

      <div className="px-4 pt-4 pb-10 space-y-4">
        <div className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-1.5">
          <p className="text-sm font-extrabold text-navy-900">
            {ticket.originCity} &rarr; {ticket.destinationCity}
          </p>
          <p className="text-xs text-ink-secondary tabular-nums">
            {formatDateSP(ticket.departsAt)} às {formatTimeSP(ticket.departsAt)} • Poltrona{' '}
            {ticket.seatLabel}
          </p>
          <p className="text-xs text-navy-900 font-medium">Passageiro: {ticket.passengerName}</p>
        </div>

        <div className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-3 text-xs">
          <h2 className="text-sm font-bold text-navy-900">Condições de cancelamento</h2>

          <div className="flex justify-between text-ink-secondary tabular-nums">
            <span>Valor original da passagem</span>
            <span className="font-semibold text-navy-900">{formatCentsBRL(ticket.paidCents)}</span>
          </div>
          <div className="flex justify-between text-ink-secondary tabular-nums">
            <span>Taxa ou retenção aplicável</span>
            <span className="font-semibold text-navy-900">{formatCentsBRL(quote.retentionCents)}</span>
          </div>
          <div className="pt-2.5 border-t border-slate-100 flex justify-between items-baseline tabular-nums">
            <span className="font-bold text-navy-900">Valor estimado do reembolso</span>
            <span className="text-lg font-extrabold text-emerald-700">
              {formatCentsBRL(quote.refundCents)}
            </span>
          </div>
          <p className="text-[11px] text-ink-secondary">
            Prazo estimado de processamento via Pix: até 1 dia útil após a confirmação.
          </p>
        </div>

        <div className="rounded-2xl bg-amber-50 border border-amber-200 p-3.5 flex items-start gap-2.5 text-xs text-amber-900">
          <AlertCircle className="w-4 h-4 text-amber-600 shrink-0 mt-0.5" />
          <span>
            {quote.allowed
              ? 'Confira as condições antes de confirmar o cancelamento. O bilhete será invalidado imediatamente.'
              : quote.reason}
          </span>
        </div>

        {errorMsg && (
          <div role="alert" className="rounded-xl bg-rose-50 border border-rose-200 p-3 text-xs text-rose-700">
            {errorMsg}
          </div>
        )}

        <div className="space-y-2.5 pt-2">
          <Button fullWidth variant="secondary" onClick={() => navigate(-1)}>
            Manter minha viagem
          </Button>
          <Button
            fullWidth
            variant="danger"
            disabled={!quote.allowed}
            loading={submitting}
            onClick={handleConfirm}
          >
            Confirmar cancelamento
          </Button>
        </div>
      </div>
    </MobileShell>
  );
}
