import React from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { CheckCircle2, Ticket as TicketIcon, Home } from 'lucide-react';
import { formatDateSP, formatTimeSP, type Ticket } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { Button } from '../../components/ui/Button';
import { SmartImage } from '../../components/ui/SmartImage';

export function ConfirmationPage() {
  const location = useLocation();
  const navigate = useNavigate();
  const ticket = (location.state as { ticket?: Ticket } | null)?.ticket;

  return (
    <MobileShell className="bg-white">
      <div className="flex-1 px-6 py-10 flex flex-col items-center justify-between text-center">
        <div />

        <div className="w-full space-y-6">
          <div className="animate-rf-pop-in w-20 h-20 rounded-full bg-emerald-100 text-emerald-600 flex items-center justify-center mx-auto">
            <CheckCircle2 className="w-11 h-11" />
          </div>

          <div>
            <h1 className="text-2xl font-extrabold text-navy-900">Passagem confirmada!</h1>
            <p className="mt-1.5 text-sm text-ink-secondary">
              Está tudo certo! Sua viagem já está garantida.
            </p>
          </div>

          {ticket && (
            <div className="bg-surface-bg rounded-2xl p-4 border border-slate-200/80 text-left space-y-2 text-xs">
              <div className="flex justify-between">
                <span className="text-ink-secondary">Trecho</span>
                <span className="font-bold text-navy-900">
                  {ticket.originCity} &rarr; {ticket.destinationCity}
                </span>
              </div>
              <div className="flex justify-between tabular-nums">
                <span className="text-ink-secondary">Data e horário</span>
                <span className="font-bold text-navy-900">
                  {formatDateSP(ticket.departsAt)} às {formatTimeSP(ticket.departsAt)}
                </span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-secondary">Passageiro</span>
                <span className="font-bold text-navy-900">{ticket.passengerName}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-ink-secondary">Poltrona</span>
                <span className="font-bold text-orange-500">Poltrona {ticket.seatLabel}</span>
              </div>
            </div>
          )}

          <div className="space-y-3 pt-2">
            <Button
              fullWidth
              onClick={() => navigate(ticket ? `/tickets/${ticket.id}` : '/my-trips')}
            >
              <TicketIcon className="w-4 h-4" />
              <span>Ver minha passagem</span>
            </Button>
            <Button variant="outline" fullWidth onClick={() => navigate('/home')}>
              <Home className="w-4 h-4" />
              <span>Voltar ao início</span>
            </Button>
          </div>
        </div>

        <SmartImage
          basePath="/assets/banana/banana-van"
          alt=""
          aria-hidden="true"
          className="w-44 h-auto opacity-80 mt-6 rounded-xl"
        />
      </div>
    </MobileShell>
  );
}
