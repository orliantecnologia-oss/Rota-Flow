import React, { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { QRCodeSVG } from 'qrcode.react';
import {
  CheckCircle2,
  XCircle,
  Download,
  Share2,
  Sun,
  ArrowRight,
  Ban,
} from 'lucide-react';
import { formatDateSP, formatTimeSP } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { RotaFlowLogo } from '../../components/ui/RotaFlowLogo';
import { Button } from '../../components/ui/Button';
import { api } from '../../services/api';

export function TicketPage() {
  const { ticketId = '' } = useParams();
  const navigate = useNavigate();
  const [highBrightness, setHighBrightness] = useState(false);

  const { data: ticket, isLoading } = useQuery({
    queryKey: ['ticket', ticketId],
    queryFn: () => api.getTicket(ticketId),
    enabled: Boolean(ticketId),
  });

  if (isLoading) {
    return (
      <MobileShell>
        <PageHeader title="Minha passagem" />
        <div className="p-4">
          <div className="h-96 rounded-3xl bg-white animate-pulse" />
        </div>
      </MobileShell>
    );
  }

  if (!ticket) {
    return (
      <MobileShell>
        <PageHeader title="Minha passagem" />
        <div className="p-6 text-center">
          <p className="text-sm font-bold text-navy-900">Passagem não encontrada.</p>
          <Button className="mt-4" onClick={() => navigate('/my-trips')}>
            Ver minhas viagens
          </Button>
        </div>
      </MobileShell>
    );
  }

  const isCancelled = ticket.status === 'cancelled';

  const handleShare = async () => {
    const text = `Passagem RotaFlow ${ticket.code}: ${ticket.originCity} → ${ticket.destinationCity} em ${formatDateSP(
      ticket.departsAt,
    )} às ${formatTimeSP(ticket.departsAt)} (Poltrona ${ticket.seatLabel}).`;
    if (navigator.share) {
      await navigator.share({ title: `Passagem ${ticket.code}`, text });
    } else {
      await navigator.clipboard?.writeText(text);
    }
  };

  return (
    <MobileShell className={highBrightness ? 'bg-white' : 'bg-surface-bg'}>
      <PageHeader
        title="Minha passagem"
        rightSlot={
          <button
            type="button"
            onClick={() => setHighBrightness((v) => !v)}
            aria-label="Aumentar contraste da tela para embarque"
            className={`w-11 h-11 rounded-full flex items-center justify-center transition ${
              highBrightness ? 'bg-orange-500 text-white' : 'text-navy-900 hover:bg-slate-100'
            }`}
          >
            <Sun className="w-5 h-5" />
          </button>
        }
      />

      <div className="px-4 pt-3 pb-10 space-y-4">
        {/* Boarding Pass Card */}
        <article className="bg-white rounded-[24px] overflow-hidden shadow-soft border border-slate-200/80">
          {/* Header */}
          <div className="bg-navy-900 text-white px-5 py-4 flex items-center justify-between">
            <RotaFlowLogo variant="light" size="sm" />
            <div className="text-right">
              <p className="text-[10px] text-slate-300">Bilhete Nº</p>
              <p className="text-xs font-bold tabular-nums">{ticket.code}</p>
            </div>
          </div>

          <div className="p-5 space-y-4">
            {/* Status Pill */}
            <div className="flex items-center justify-between">
              <span
                className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold ${
                  isCancelled
                    ? 'bg-rose-100 text-rose-700'
                    : 'bg-emerald-100 text-emerald-700'
                }`}
              >
                {isCancelled ? (
                  <>
                    <XCircle className="w-3.5 h-3.5" />
                    <span>Cancelada</span>
                  </>
                ) : (
                  <>
                    <CheckCircle2 className="w-3.5 h-3.5" />
                    <span>Confirmada</span>
                  </>
                )}
              </span>

              {ticket.isDemo && (
                <span className="px-2.5 py-0.5 rounded-full bg-slate-100 text-ink-secondary text-[10px] font-semibold">
                  Demonstração
                </span>
              )}
            </div>

            {/* Route */}
            <div className="flex items-center justify-between gap-2 py-2 border-y border-slate-100">
              <div>
                <p className="text-base font-extrabold text-navy-900 uppercase">
                  {ticket.originCity}
                </p>
                <p className="text-xs text-ink-secondary">{ticket.originState}</p>
              </div>
              <ArrowRight className="w-5 h-5 text-orange-500 shrink-0" />
              <div className="text-right">
                <p className="text-base font-extrabold text-navy-900 uppercase">
                  {ticket.destinationCity}
                </p>
                <p className="text-xs text-ink-secondary">{ticket.destinationState}</p>
              </div>
            </div>

            {/* Details Grid */}
            <div className="grid grid-cols-3 gap-3 text-xs tabular-nums">
              <div>
                <p className="text-[10px] text-ink-secondary uppercase">Data</p>
                <p className="font-bold text-navy-900 mt-0.5">{formatDateSP(ticket.departsAt)}</p>
              </div>
              <div>
                <p className="text-[10px] text-ink-secondary uppercase">Embarque</p>
                <p className="font-bold text-navy-900 mt-0.5">{formatTimeSP(ticket.departsAt)}</p>
              </div>
              <div>
                <p className="text-[10px] text-ink-secondary uppercase">Poltrona</p>
                <p className="font-extrabold text-orange-500 mt-0.5">{ticket.seatLabel}</p>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3 text-xs pt-1">
              <div>
                <p className="text-[10px] text-ink-secondary uppercase">Passageiro</p>
                <p className="font-bold text-navy-900 mt-0.5 truncate">{ticket.passengerName}</p>
                <p className="text-[11px] text-ink-secondary tabular-nums">{ticket.passengerCpfMasked}</p>
              </div>
              <div>
                <p className="text-[10px] text-ink-secondary uppercase">Veículo e Local</p>
                <p className="font-bold text-navy-900 mt-0.5">{ticket.categoryLabel}</p>
                <p className="text-[11px] text-ink-secondary truncate">{ticket.boardingStopName}</p>
              </div>
            </div>

            {/* Perforated Divider with boarding pass notches */}
            <div className="relative py-2 -mx-5 flex items-center">
              <span className="w-4 h-7 rounded-r-full bg-surface-bg border-y border-r border-slate-200/80 shrink-0" />
              <div className="flex-1 border-t-2 border-dashed border-slate-200 mx-2" />
              <span className="w-4 h-7 rounded-l-full bg-surface-bg border-y border-l border-slate-200/80 shrink-0" />
            </div>

            {/* QR Code Area */}
            {isCancelled ? (
              <div className="rounded-2xl bg-rose-50 border border-rose-200 p-6 text-center space-y-2">
                <Ban className="w-10 h-10 text-rose-500 mx-auto" />
                <p className="text-sm font-bold text-rose-800">Bilhete cancelado</p>
                <p className="text-xs text-rose-700">
                  Este bilhete foi cancelado e não é válido para embarque.
                </p>
              </div>
            ) : (
              <div className="text-center space-y-3">
                <div className="inline-flex p-4 rounded-2xl bg-white border-2 border-slate-100">
                  <QRCodeSVG value={ticket.qrToken} size={184} level="H" />
                </div>
                <p className="text-xs text-ink-secondary font-medium">
                  Apresente este código no momento do embarque.
                </p>
              </div>
            )}
          </div>
        </article>

        {/* Actions */}
        {!isCancelled && (
          <div className="space-y-2.5">
            <div className="grid grid-cols-2 gap-3">
              <Button variant="secondary" onClick={() => window.print()}>
                <Download className="w-4 h-4" />
                <span>Salvar</span>
              </Button>
              <Button variant="outline" onClick={handleShare}>
                <Share2 className="w-4 h-4" />
                <span>Compartilhar</span>
              </Button>
            </div>
            <Button
              variant="ghost"
              fullWidth
              onClick={() => navigate(`/tickets/${ticket.id}/cancel`)}
              className="text-rose-600 hover:bg-rose-50"
            >
              Solicitar cancelamento
            </Button>
          </div>
        )}
      </div>
    </MobileShell>
  );
}
