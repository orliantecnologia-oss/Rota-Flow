import React from 'react';
import { useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import {
  Share2,
  Calendar,
  Clock,
  Wifi,
  Briefcase,
  Armchair,
  ShieldCheck,
  MapPin,
  Flag,
  ArrowRight,
  Info,
} from 'lucide-react';
import {
  formatCentsBRL,
  formatDateSP,
  formatDurationMinutes,
  formatTimeSP,
  formatWeekdaySP,
} from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { Button } from '../../components/ui/Button';
import { SmartImage } from '../../components/ui/SmartImage';
import { api } from '../../services/api';

export function TripDetailsPage() {
  const { tripId = '' } = useParams();
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();
  const passengersCount = Number(searchParams.get('passengers') ?? 1);

  const { data: trip, isLoading } = useQuery({
    queryKey: ['trip', tripId],
    queryFn: () => api.getTripDetails(tripId),
    enabled: Boolean(tripId),
  });

  if (isLoading) {
    return (
      <MobileShell>
        <PageHeader title="Detalhes da viagem" />
        <div className="p-4 space-y-4">
          <div className="h-40 rounded-2xl bg-white animate-pulse" />
          <div className="h-32 rounded-2xl bg-white animate-pulse" />
        </div>
      </MobileShell>
    );
  }

  if (!trip) {
    return (
      <MobileShell>
        <PageHeader title="Detalhes da viagem" />
        <div className="p-6 text-center">
          <p className="text-sm font-bold text-navy-900">Viagem não encontrada.</p>
          <Button className="mt-4" onClick={() => navigate('/home')}>
            Voltar ao início
          </Button>
        </div>
      </MobileShell>
    );
  }

  const destinationImgMap: Record<string, string> = {
    'Rio de Janeiro': '/assets/banana/banana-dest-rio',
    'Cabo Frio': '/assets/banana/banana-dest-cabofrio',
    Búzios: '/assets/banana/banana-dest-buzios',
    'Rio das Ostras': '/assets/banana/banana-dest-riodasostras',
    'Arraial do Cabo': '/assets/banana/banana-dest-arraial',
    'São Paulo': '/assets/banana/banana-dest-sp',
    'Campos dos Goytacazes': '/assets/banana/banana-dest-campos',
    'Belo Horizonte': '/assets/banana/banana-dest-bh',
  };
  const bannerImg = destinationImgMap[trip.destinationCity] ?? '/assets/banana/banana-bus-hero';

  const vehicleImg =
    trip.vehicleType === 'van'
      ? '/assets/banana/banana-van'
      : trip.vehicleType === 'micro'
        ? '/assets/banana/banana-micro'
        : '/assets/banana/banana-bus-hero';

  const handleShare = async () => {
    const shareText = `Viagem RotaFlow: ${trip.originCity} → ${trip.destinationCity} em ${formatDateSP(
      trip.departsAt,
    )} às ${formatTimeSP(trip.departsAt)}.`;
    if (navigator.share) {
      await navigator.share({ title: 'RotaFlow', text: shareText });
    } else {
      await navigator.clipboard?.writeText(shareText);
    }
  };

  return (
    <MobileShell className="bg-surface-bg">
      <PageHeader
        showLogo
        rightSlot={
          <button
            type="button"
            onClick={handleShare}
            aria-label="Compartilhar viagem"
            className="w-11 h-11 rounded-full flex items-center justify-center text-navy-900 hover:bg-slate-100"
          >
            <Share2 className="w-5 h-5" />
          </button>
        }
      />

      <div className="px-4 pt-3 pb-28 space-y-4">
        <div>
          <h1 className="text-xl font-extrabold text-navy-900">Detalhes da viagem</h1>
          <p className="text-xs text-ink-secondary">
            Confira todas as informações antes de reservar.
          </p>
        </div>

        {/* Route Banner Card */}
        <div className="bg-white rounded-[20px] overflow-hidden shadow-soft border border-slate-100">
          <div className="relative bg-navy-900 text-white px-4 py-4">
            <SmartImage
              basePath={bannerImg}
              alt=""
              aria-hidden="true"
              className="absolute inset-0 w-full h-full object-cover opacity-30"
            />
            <div className="absolute inset-0 bg-gradient-to-r from-[#071320]/90 via-[#071320]/70 to-[#071320]/85" />
            <div className="relative z-10 flex items-center justify-between gap-2 text-sm font-bold">
              <span className="truncate">
                {trip.originCity} - {trip.originState}
              </span>
              <span className="w-7 h-7 rounded-full bg-white text-navy-900 flex items-center justify-center shrink-0">
                <ArrowRight className="w-4 h-4" />
              </span>
              <span className="truncate">
                {trip.destinationCity} - {trip.destinationState}
              </span>
            </div>
          </div>

          <div className="grid grid-cols-3 divide-x divide-slate-100 py-3 px-2 text-center tabular-nums">
            <div>
              <p className="text-xs font-bold text-navy-900 inline-flex items-center gap-1">
                <Calendar className="w-3.5 h-3.5 text-navy-900" />
                {formatDateSP(trip.departsAt)}
              </p>
              <p className="text-[11px] text-ink-secondary">{formatWeekdaySP(trip.departsAt)}</p>
            </div>
            <div>
              <p className="text-xs font-bold text-navy-900 inline-flex items-center gap-1">
                <Clock className="w-3.5 h-3.5 text-navy-900" />
                {formatTimeSP(trip.departsAt)}
              </p>
              <p className="text-[11px] text-ink-secondary">Saída</p>
            </div>
            <div>
              <p className="text-xs font-bold text-navy-900 inline-flex items-center gap-1">
                <Clock className="w-3.5 h-3.5 text-orange-500" />
                {formatTimeSP(trip.arrivesAt)}
              </p>
              <p className="text-[11px] text-ink-secondary">Chegada estimada</p>
            </div>
          </div>
        </div>

        {/* Itinerary & Duration */}
        <div className="flex items-stretch gap-3">
          <div className="flex-1 bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-4">
            {trip.stops.map((stop, idx) => (
              <div key={stop.id} className="flex items-start gap-3">
                <div className="flex flex-col items-center">
                  {idx === 0 ? (
                    <MapPin className="w-4 h-4 text-navy-900 shrink-0" />
                  ) : (
                    <Flag className="w-4 h-4 text-orange-500 shrink-0" />
                  )}
                  {idx < trip.stops.length - 1 && <div className="w-0.5 h-7 bg-slate-200 my-1" />}
                </div>
                <div className="min-w-0">
                  <p className="text-xs font-bold text-navy-900">
                    {stop.city} - {stop.state}
                  </p>
                  <p className="text-[11px] text-ink-secondary leading-snug">{stop.stopName}</p>
                </div>
              </div>
            ))}
          </div>

          <div className="w-28 bg-blue-50/90 rounded-2xl p-3 border border-blue-100 flex flex-col items-center justify-center text-center">
            <Clock className="w-5 h-5 text-navy-900" />
            <p className="mt-1.5 text-sm font-extrabold text-navy-900 tabular-nums">
              {formatDurationMinutes(trip.durationMinutes)}
            </p>
            <p className="text-[10px] text-ink-secondary leading-tight mt-0.5">Duração da viagem</p>
          </div>
        </div>

        {/* Vehicle & Amenities */}
        <div className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 flex items-center gap-3.5">
          <SmartImage
            basePath={vehicleImg}
            alt={trip.vehicleModel}
            className="w-28 h-24 rounded-xl object-cover bg-surface-bg shrink-0"
          />
          <div className="flex-1 min-w-0">
            <h2 className="text-sm font-extrabold text-navy-900">{trip.categoryLabel}</h2>
            <p className="text-[11px] text-ink-secondary truncate">{trip.vehicleModel}</p>
            <div className="mt-2.5 grid grid-cols-3 gap-1.5 text-center text-[10px] text-navy-900 font-medium">
              <div className="flex flex-col items-center gap-1">
                <Armchair className="w-4 h-4 text-navy-900" />
                <span>Poltronas</span>
              </div>
              <div className="flex flex-col items-center gap-1">
                <Wifi className="w-4 h-4 text-navy-900" />
                <span>Wi-Fi</span>
              </div>
              <div className="flex flex-col items-center gap-1">
                <Briefcase className="w-4 h-4 text-navy-900" />
                <span>Bagageiro</span>
              </div>
            </div>
          </div>
        </div>

        {/* Important Info */}
        <div className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 space-y-3">
          <div className="flex items-center gap-2 text-xs font-bold text-navy-900">
            <Info className="w-4 h-4 text-navy-900" />
            <h2>Informações importantes</h2>
          </div>

          <div className="grid grid-cols-3 gap-2.5 pt-1">
            <div className="text-[11px]">
              <p className="font-bold text-navy-900 flex items-center gap-1">
                <ShieldCheck className="w-3.5 h-3.5 text-navy-900 shrink-0" />
                <span>Cancelamento</span>
              </p>
              <p className="mt-1 text-ink-secondary leading-snug">{trip.cancellationSummary}</p>
            </div>
            <div className="text-[11px]">
              <p className="font-bold text-navy-900 flex items-center gap-1">
                <Briefcase className="w-3.5 h-3.5 text-navy-900 shrink-0" />
                <span>Bagagem</span>
              </p>
              <p className="mt-1 text-ink-secondary leading-snug">{trip.baggageAllowance}</p>
            </div>
            <div className="text-[11px]">
              <p className="font-bold text-navy-900 flex items-center gap-1">
                <MapPin className="w-3.5 h-3.5 text-navy-900 shrink-0" />
                <span>Embarque</span>
              </p>
              <p className="mt-1 text-ink-secondary leading-snug">{trip.stops[0]?.stopName}</p>
            </div>
          </div>
        </div>
      </div>

      {/* Sticky Footer CTA */}
      <footer className="fixed bottom-0 inset-x-0 z-30 flex justify-center">
        <div className="w-full max-w-md bg-white border-t border-slate-200 px-4 py-3 flex items-center justify-between gap-3 pb-[calc(12px+env(safe-area-inset-bottom))]">
          <div>
            <p className="text-[10px] text-ink-secondary">A partir de</p>
            <p className="text-xl font-extrabold text-navy-900 tabular-nums leading-none">
              {formatCentsBRL(trip.basePriceCents)}
            </p>
            <p className="text-[10px] text-ink-secondary mt-0.5">por passageiro</p>
          </div>
          <Button
            className="flex-1"
            onClick={() => navigate(`/trips/${trip.id}/seats?passengers=${passengersCount}`)}
          >
            <Armchair className="w-4 h-4" />
            <span>Escolher poltronas</span>
            <ArrowRight className="w-4 h-4" />
          </Button>
        </div>
      </footer>
    </MobileShell>
  );
}
