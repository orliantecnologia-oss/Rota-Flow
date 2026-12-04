import React, { useMemo, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import {
  ArrowLeftRight,
  Calendar,
  Users,
  Edit3,
  Clock,
  Bus,
  Armchair,
  Star,
  ShieldCheck,
  ArrowRight,
} from 'lucide-react';
import {
  formatCentsBRL,
  formatDurationMinutes,
  formatTimeSP,
  type VehicleType,
} from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { Button } from '../../components/ui/Button';
import { SmartImage } from '../../components/ui/SmartImage';
import { api } from '../../services/api';

type SortMode = 'time' | 'price' | 'duration';

export function ResultsPage() {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();

  const originCity = searchParams.get('origin') ?? 'Itaperuna';
  const destinationCity = searchParams.get('destination') ?? 'Rio de Janeiro';
  const travelDate = searchParams.get('date') ?? new Date(Date.now() + 86_400_000).toISOString().slice(0, 10);
  const passengersCount = Number(searchParams.get('passengers') ?? 1);

  const [sortBy, setSortBy] = useState<SortMode>('time');
  const [vehicleFilter, setVehicleFilter] = useState<VehicleType | 'all'>('all');

  const { data: trips = [], isLoading, isError, refetch } = useQuery({
    queryKey: ['trips', originCity, destinationCity, travelDate, passengersCount],
    queryFn: () =>
      api.searchTrips({
        tenantSlug: 'rotaflow-express',
        originCity,
        destinationCity,
        travelDate,
        passengersCount,
      }),
  });

  const filteredTrips = useMemo(() => {
    const list = vehicleFilter === 'all' ? trips : trips.filter((t) => t.vehicleType === vehicleFilter);
    return [...list].sort((a, b) => {
      if (sortBy === 'price') return a.basePriceCents - b.basePriceCents;
      if (sortBy === 'duration') return a.durationMinutes - b.durationMinutes;
      return new Date(a.departsAt).getTime() - new Date(b.departsAt).getTime();
    });
  }, [trips, sortBy, vehicleFilter]);

  const vehicleImage = (type: VehicleType) => {
    if (type === 'van') return '/assets/banana/banana-van';
    if (type === 'micro') return '/assets/banana/banana-micro';
    return '/assets/banana/banana-bus-hero';
  };

  return (
    <MobileShell showBottomNav className="bg-surface-bg">
      <PageHeader showLogo onBack={() => navigate('/home')} />

      {/* Search Summary Bar */}
      <div className="px-4 pt-3">
        <div className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 space-y-2">
          <div className="flex items-center justify-between gap-2 text-xs font-bold text-navy-900">
            <span className="truncate">{originCity}</span>
            <ArrowLeftRight className="w-3.5 h-3.5 text-ink-secondary shrink-0" />
            <span className="truncate">{destinationCity}</span>
          </div>
          <div className="flex items-center justify-between text-[11px] text-ink-secondary tabular-nums">
            <div className="flex items-center gap-3">
              <span className="inline-flex items-center gap-1">
                <Calendar className="w-3.5 h-3.5 text-navy-900" />
                {travelDate.split('-').reverse().join('/')}
              </span>
              <span className="inline-flex items-center gap-1">
                <Users className="w-3.5 h-3.5 text-navy-900" />
                {passengersCount} {passengersCount === 1 ? 'passageiro' : 'passageiros'}
              </span>
            </div>
            <button
              type="button"
              onClick={() => navigate('/home')}
              className="inline-flex items-center gap-1 font-semibold text-navy-900 hover:text-orange-500"
            >
              <Edit3 className="w-3.5 h-3.5" />
              <span>Editar</span>
            </button>
          </div>
        </div>
      </div>

      {/* Heading & Filter Chips */}
      <div className="px-4 mt-4">
        <h1 className="text-xl font-extrabold text-navy-900">Viagens disponíveis</h1>
        <p className="text-xs text-ink-secondary mt-0.5">
          {filteredTrips.length > 0
            ? 'Encontramos opções para sua viagem.'
            : 'Nenhuma viagem encontrada para os filtros selecionados.'}
        </p>

        <div className="flex gap-2 overflow-x-auto no-scrollbar mt-3 pb-1">
          {(
            [
              { key: 'time', label: 'Mais cedo' },
              { key: 'price', label: 'Menor preço' },
              { key: 'duration', label: 'Mais rápido' },
            ] as const
          ).map((item) => (
            <button
              key={item.key}
              type="button"
              onClick={() => setSortBy(item.key)}
              className={`shrink-0 px-3.5 py-2 rounded-full text-xs font-semibold border transition ${
                sortBy === item.key
                  ? 'bg-navy-900 text-white border-navy-900'
                  : 'bg-white text-navy-900 border-slate-200 hover:border-slate-300'
              }`}
            >
              {item.label}
            </button>
          ))}
        </div>

        <div className="flex gap-1.5 overflow-x-auto no-scrollbar mt-2 pb-1">
          {(
            [
              { key: 'all', label: 'Todos veículos' },
              { key: 'van', label: 'Van' },
              { key: 'bus', label: 'Ônibus' },
              { key: 'micro', label: 'Micro' },
            ] as const
          ).map((item) => (
            <button
              key={item.key}
              type="button"
              onClick={() => setVehicleFilter(item.key)}
              className={`shrink-0 px-3 py-1.5 rounded-full text-[11px] font-semibold transition ${
                vehicleFilter === item.key
                  ? 'bg-orange-500 text-white'
                  : 'bg-white/80 text-ink-secondary hover:text-navy-900'
              }`}
            >
              {item.label}
            </button>
          ))}
        </div>
      </div>

      {/* Results List */}
      <div className="px-4 mt-4 space-y-3.5 pb-6">
        {isLoading && (
          <div className="space-y-3" aria-busy="true">
            {[1, 2, 3].map((n) => (
              <div key={n} className="h-36 rounded-2xl bg-white animate-pulse border border-slate-100" />
            ))}
          </div>
        )}

        {isError && (
          <div className="bg-white rounded-2xl p-5 text-center border border-rose-200">
            <p className="text-sm font-semibold text-rose-700">Não foi possível carregar as viagens.</p>
            <Button variant="outline" className="mt-3" onClick={() => refetch()}>
              Tentar novamente
            </Button>
          </div>
        )}

        {!isLoading && !isError && filteredTrips.length === 0 && (
          <div className="bg-white rounded-2xl p-6 text-center shadow-soft border border-slate-100">
            <p className="text-sm font-bold text-navy-900">Nenhuma viagem disponível</p>
            <p className="mt-1 text-xs text-ink-secondary">
              Tente alterar a data ou limpar o filtro de veículo.
            </p>
            <Button variant="outline" className="mt-4" onClick={() => setVehicleFilter('all')}>
              Mostrar todos os veículos
            </Button>
          </div>
        )}

        {filteredTrips.map((trip, index) => (
          <article
            key={trip.id}
            style={{ animationDelay: `${Math.min(index, 6) * 50}ms` }}
            className={`animate-rf-fade-up bg-white rounded-[20px] p-4 shadow-soft transition space-y-3 ${
              trip.isBestOption ? 'ring-2 ring-orange-500/80' : 'border border-slate-100'
            }`}
          >
            {/* Row 1: Category / Best Option Badge + Price */}
            <div className="flex items-start justify-between gap-3">
              <div className="flex flex-wrap items-center gap-1.5 min-w-0">
                {trip.isBestOption && (
                  <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-orange-500 text-white text-[10px] font-bold">
                    <Star className="w-3 h-3 fill-current" />
                    Melhor opção
                  </span>
                )}
                <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-navy-900/5 text-navy-900 text-[11px] font-semibold">
                  <Bus className="w-3 h-3" />
                  {trip.categoryLabel}
                </span>
              </div>

              <div className="text-right shrink-0">
                <p className="text-lg font-extrabold text-navy-900 tabular-nums leading-none">
                  {formatCentsBRL(trip.basePriceCents)}
                </p>
                <p className="text-[10px] text-ink-secondary mt-0.5">por passageiro</p>
              </div>
            </div>

            {/* Row 2: Vehicle Thumbnail + Clean Timeline */}
            <div className="flex items-center gap-3">
              <SmartImage
                basePath={vehicleImage(trip.vehicleType)}
                alt={trip.categoryLabel}
                className="w-20 h-16 rounded-xl object-cover bg-surface-bg shrink-0"
              />

              <div className="flex-1 min-w-0 flex items-center justify-between gap-2 tabular-nums">
                <div className="min-w-0">
                  <p className="text-base font-extrabold text-navy-900 leading-none">
                    {formatTimeSP(trip.departsAt)}
                  </p>
                  <p className="text-[11px] text-ink-secondary truncate mt-1">{trip.originCity}</p>
                </div>

                <div className="flex flex-col items-center shrink-0 px-1">
                  <span className="text-[10px] font-semibold text-ink-secondary inline-flex items-center gap-1 whitespace-nowrap">
                    <Clock className="w-3 h-3 text-navy-900/70" />
                    {formatDurationMinutes(trip.durationMinutes)}
                  </span>
                  <div className="w-12 h-px bg-slate-300 my-1 relative">
                    <span className="absolute -right-0.5 -top-[3px] w-1.5 h-1.5 rounded-full bg-orange-500" />
                  </div>
                </div>

                <div className="min-w-0 text-right">
                  <p className="text-base font-extrabold text-navy-900 leading-none">
                    {formatTimeSP(trip.arrivesAt)}
                  </p>
                  <p className="text-[11px] text-ink-secondary truncate mt-1">{trip.destinationCity}</p>
                </div>
              </div>
            </div>

            {/* Row 3: Amenities & Seats + CTA */}
            <div className="pt-2.5 border-t border-slate-100 flex items-center justify-between gap-2">
              <div className="min-w-0">
                <p className="text-[11px] font-semibold text-navy-900 inline-flex items-center gap-1">
                  <Armchair className="w-3.5 h-3.5 text-orange-500 shrink-0" />
                  <span>{trip.availableSeatsCount} assentos livres</span>
                </p>
                <p className="text-[10px] text-ink-secondary truncate mt-0.5">{trip.vehicleModel}</p>
              </div>

              <button
                type="button"
                onClick={() => navigate(`/trips/${trip.id}?passengers=${passengersCount}`)}
                className="shrink-0 inline-flex items-center gap-1.5 px-4 py-2.5 rounded-full bg-orange-500 hover:bg-orange-600 text-white text-xs font-bold shadow-cta active:scale-95 transition"
              >
                <span>Selecionar</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </button>
            </div>
          </article>
        ))}

        {/* Trust Bar */}
        <div className="bg-white rounded-2xl p-3.5 border border-slate-100 flex items-center gap-3">
          <ShieldCheck className="w-6 h-6 text-navy-900 shrink-0" />
          <div>
            <p className="text-xs font-bold text-navy-900">Compra 100% segura</p>
            <p className="text-[11px] text-ink-secondary">
              Seus dados e pagamento protegidos com confirmação instantânea via Pix.
            </p>
          </div>
        </div>
      </div>
    </MobileShell>
  );
}
