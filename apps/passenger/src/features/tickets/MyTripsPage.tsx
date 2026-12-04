import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Calendar, Clock, ArrowRight, CheckCircle2, XCircle, Armchair } from 'lucide-react';
import { formatDateSP, formatTimeSP } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { Button } from '../../components/ui/Button';
import { api } from '../../services/api';

type TabKey = 'upcoming' | 'completed' | 'cancelled';

export function MyTripsPage() {
  const [tab, setTab] = useState<TabKey>('upcoming');
  const navigate = useNavigate();

  const { data: tickets = [], isLoading } = useQuery({
    queryKey: ['my-tickets'],
    queryFn: () => api.listMyTickets(),
  });

  const now = Date.now();
  const filtered = tickets.filter((t) => {
    if (tab === 'cancelled') return t.status === 'cancelled';
    if (tab === 'completed') return t.status === 'used' || (t.status === 'valid' && new Date(t.departsAt).getTime() < now);
    return t.status === 'valid' && new Date(t.departsAt).getTime() >= now;
  });

  return (
    <MobileShell showBottomNav className="bg-surface-bg">
      <header className="bg-white px-5 pt-5 pb-3 border-b border-slate-100">
        <h1 className="text-xl font-extrabold text-navy-900">Minhas viagens</h1>
        <p className="text-xs text-ink-secondary mt-0.5">
          Acompanhe suas reservas em um só lugar.
        </p>

        <div className="grid grid-cols-3 gap-1.5 mt-4 bg-surface-bg p-1 rounded-xl" role="tablist">
          {(
            [
              { key: 'upcoming', label: 'Próximas' },
              { key: 'completed', label: 'Concluídas' },
              { key: 'cancelled', label: 'Canceladas' },
            ] as const
          ).map((item) => (
            <button
              key={item.key}
              type="button"
              role="tab"
              aria-selected={tab === item.key}
              onClick={() => setTab(item.key)}
              className={`min-h-[38px] rounded-lg text-xs font-bold transition ${
                tab === item.key
                  ? 'bg-white text-navy-900 shadow-sm'
                  : 'text-ink-secondary hover:text-navy-900'
              }`}
            >
              {item.label}
            </button>
          ))}
        </div>
      </header>

      <div className="px-4 pt-4 pb-6 space-y-3">
        {isLoading && <div className="h-32 rounded-2xl bg-white animate-pulse" />}

        {!isLoading && filtered.length === 0 && (
          <div className="bg-white rounded-2xl p-6 text-center shadow-soft border border-slate-100">
            <p className="text-sm font-bold text-navy-900">Nenhuma viagem nesta aba</p>
            <p className="mt-1 text-xs text-ink-secondary">
              Quando você reservar uma passagem, ela aparecerá aqui com seu QR Code.
            </p>
            <Button className="mt-4" onClick={() => navigate('/home')}>
              Buscar viagens
            </Button>
          </div>
        )}

        {filtered.map((t) => (
          <article
            key={t.id}
            className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-3"
          >
            <div className="flex items-center justify-between gap-2">
              <p className="text-sm font-extrabold text-navy-900 truncate">
                {t.originCity} &rarr; {t.destinationCity}
              </p>
              <span
                className={`inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-bold shrink-0 ${
                  t.status === 'cancelled'
                    ? 'bg-rose-100 text-rose-700'
                    : 'bg-emerald-100 text-emerald-700'
                }`}
              >
                {t.status === 'cancelled' ? (
                  <XCircle className="w-3 h-3" />
                ) : (
                  <CheckCircle2 className="w-3 h-3" />
                )}
                {t.status === 'cancelled' ? 'Cancelada' : 'Confirmada'}
              </span>
            </div>

            <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-ink-secondary tabular-nums">
              <span className="inline-flex items-center gap-1">
                <Calendar className="w-3.5 h-3.5 text-navy-900" />
                {formatDateSP(t.departsAt)}
              </span>
              <span className="inline-flex items-center gap-1">
                <Clock className="w-3.5 h-3.5 text-navy-900" />
                {formatTimeSP(t.departsAt)}
              </span>
              <span className="inline-flex items-center gap-1">
                <Armchair className="w-3.5 h-3.5 text-orange-500" />
                Poltrona {t.seatLabel}
              </span>
            </div>

            <div className="pt-2 border-t border-slate-100 flex items-center justify-between">
              <span className="text-[11px] text-ink-secondary">{t.categoryLabel}</span>
              <button
                type="button"
                onClick={() => navigate(`/tickets/${t.id}`)}
                className="inline-flex items-center gap-1 text-xs font-bold text-orange-500 hover:underline"
              >
                <span>Ver passagem</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </button>
            </div>
          </article>
        ))}
      </div>
    </MobileShell>
  );
}
