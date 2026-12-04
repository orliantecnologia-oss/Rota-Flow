import React, { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  Menu,
  Bell,
  User,
  Search,
  MapPin,
  ArrowLeftRight,
  Calendar,
  Users,
  ChevronLeft,
  ChevronRight,
  CheckCircle2,
  Clock,
} from 'lucide-react';
import { formatDateSP, formatTimeSP, getSaoPauloDateKey, type Ticket } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { RotaFlowLogo } from '../../components/ui/RotaFlowLogo';
import { SideDrawer } from '../../components/ui/SideDrawer';
import { Button } from '../../components/ui/Button';
import { SmartImage } from '../../components/ui/SmartImage';
import { api } from '../../services/api';
import { useAuth } from '../../services/authContext';

const POPULAR_DESTINATIONS = [
  {
    city: 'Rio de Janeiro',
    state: 'RJ',
    origin: 'Itaperuna',
    priceHint: 'A partir de R$ 69,90',
    image: '/assets/banana/banana-dest-rio',
  },
  {
    city: 'Cabo Frio',
    state: 'RJ',
    origin: 'Rio de Janeiro',
    priceHint: 'A partir de R$ 59,90',
    image: '/assets/banana/banana-dest-cabofrio',
  },
  {
    city: 'Búzios',
    state: 'RJ',
    origin: 'Rio de Janeiro',
    priceHint: 'A partir de R$ 64,90',
    image: '/assets/banana/banana-dest-buzios',
  },
  {
    city: 'Rio das Ostras',
    state: 'RJ',
    origin: 'Rio de Janeiro',
    priceHint: 'A partir de R$ 67,90',
    image: '/assets/banana/banana-dest-riodasostras',
  },
  {
    city: 'Arraial do Cabo',
    state: 'RJ',
    origin: 'Rio de Janeiro',
    priceHint: 'A partir de R$ 66,90',
    image: '/assets/banana/banana-dest-arraial',
  },
  {
    city: 'São Paulo',
    state: 'SP',
    origin: 'Rio de Janeiro',
    priceHint: 'A partir de R$ 119,90',
    image: '/assets/banana/banana-dest-sp',
  },
  {
    city: 'Campos dos Goytacazes',
    state: 'RJ',
    origin: 'Itaperuna',
    priceHint: 'A partir de R$ 36,90',
    image: '/assets/banana/banana-dest-campos',
  },
  {
    city: 'Belo Horizonte',
    state: 'MG',
    origin: 'Rio de Janeiro',
    priceHint: 'A partir de R$ 134,90',
    image: '/assets/banana/banana-dest-bh',
  },
] as const;

export function HomePage() {
  const { user } = useAuth();
  const navigate = useNavigate();

  const todayKey = getSaoPauloDateKey(new Date().toISOString());
  const tomorrowKey = getSaoPauloDateKey(new Date(Date.now() + 86_400_000).toISOString());
  const [cities, setCities] = useState<string[]>([
    'Itaperuna',
    'Rio de Janeiro',
    'Campos dos Goytacazes',
    'Cabo Frio',
    'São Paulo',
  ]);
  const [originCity, setOriginCity] = useState('Itaperuna');
  const [destinationCity, setDestinationCity] = useState('Rio de Janeiro');
  const [travelDate, setTravelDate] = useState(tomorrowKey);
  const [passengersCount, setPassengersCount] = useState(1);
  const [formError, setFormError] = useState<string | null>(null);
  const [nextTicket, setNextTicket] = useState<Ticket | null>(null);
  const [drawerOpen, setDrawerOpen] = useState(false);

  const carouselRef = useRef<HTMLDivElement | null>(null);
  const dragState = useRef({ isDown: false, startX: 0, scrollLeft: 0, moved: false });

  const scrollCarousel = (dir: -1 | 1) => {
    carouselRef.current?.scrollBy({ left: dir * 240, behavior: 'smooth' });
  };

  const handleMouseDown = (e: React.MouseEvent<HTMLDivElement>) => {
    const el = carouselRef.current;
    if (!el) return;
    dragState.current = {
      isDown: true,
      startX: e.pageX - el.offsetLeft,
      scrollLeft: el.scrollLeft,
      moved: false,
    };
  };

  const handleMouseMove = (e: React.MouseEvent<HTMLDivElement>) => {
    const el = carouselRef.current;
    if (!el || !dragState.current.isDown) return;
    e.preventDefault();
    const x = e.pageX - el.offsetLeft;
    const walk = x - dragState.current.startX;
    if (Math.abs(walk) > 6) dragState.current.moved = true;
    el.scrollLeft = dragState.current.scrollLeft - walk;
  };

  const stopDrag = () => {
    dragState.current.isDown = false;
  };

  useEffect(() => {
    void api.getCities().then((loaded) => {
      if (loaded.length > 0) setCities(loaded);
    });
    void api.listMyTickets().then((tickets) => {
      const upcoming = tickets.find(
        (t) => t.status === 'valid' && new Date(t.departsAt).getTime() > Date.now(),
      );
      setNextTicket(upcoming ?? null);
    });
  }, []);

  const firstName = user?.fullName.split(' ')[0] ?? 'Visitante';

  const handleSwap = () => {
    setFormError(null);
    setOriginCity(destinationCity);
    setDestinationCity(originCity);
  };

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    if (originCity.trim().toLowerCase() === destinationCity.trim().toLowerCase()) {
      setFormError('Origem e destino não podem ser iguais.');
      return;
    }
    setFormError(null);
    const qs = new URLSearchParams({
      origin: originCity,
      destination: destinationCity,
      date: travelDate,
      passengers: String(passengersCount),
    });
    navigate(`/results?${qs.toString()}`);
  };

  const quickSearch = (orig: string, dest: string) => {
    const qs = new URLSearchParams({
      origin: orig,
      destination: dest,
      date: travelDate,
      passengers: String(passengersCount),
    });
    navigate(`/results?${qs.toString()}`);
  };

  const initials = user
    ? user.fullName
        .split(' ')
        .slice(0, 2)
        .map((n) => n[0])
        .join('')
    : null;

  return (
    <MobileShell showBottomNav className="bg-surface-bg">
      <SideDrawer open={drawerOpen} onClose={() => setDrawerOpen(false)} />

      {/* Modern Curved Hero Header */}
      <section className="relative bg-navy-900 text-white px-4 pt-3.5 pb-20 rounded-b-[28px] overflow-hidden">
        <SmartImage
          basePath="/assets/banana/banana-bus-hero"
          alt=""
          aria-hidden="true"
          className="absolute inset-0 w-full h-full object-cover opacity-30"
        />
        <div className="absolute inset-0 bg-gradient-to-b from-navy-900/85 via-navy-900/75 to-navy-900/95" />

        {/* Sleek Top App Bar */}
        <header className="relative z-10 flex items-center justify-between gap-2">
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => setDrawerOpen(true)}
              aria-label="Abrir menu lateral"
              aria-expanded={drawerOpen}
              className="size-11 rounded-full bg-white/10 hover:bg-white/20 active:scale-95 flex items-center justify-center transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-500"
            >
              <Menu className="w-5 h-5 text-white" />
            </button>
            <RotaFlowLogo variant="light" size="sm" />
          </div>

          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => navigate('/my-trips')}
              aria-label="Notificações de viagem"
              className="relative size-11 rounded-full bg-white/10 hover:bg-white/20 active:scale-95 flex items-center justify-center transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-500"
            >
              <Bell className="w-5 h-5 text-white" />
              <span className="absolute top-2.5 right-2.5 w-2 h-2 rounded-full bg-orange-500 ring-2 ring-navy-900" />
            </button>
            <button
              type="button"
              onClick={() => navigate(user ? '/profile' : '/login')}
              aria-label="Acessar conta"
              className="size-11 rounded-full bg-white text-navy-900 flex items-center justify-center font-extrabold text-xs shadow-sm active:scale-95 transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-500"
            >
              {initials ? initials : <User className="w-5 h-5" />}
            </button>
          </div>
        </header>

        <div className="relative z-10 mt-5 px-1">
          <p className="text-sm font-medium text-slate-200">Olá, {firstName}!</p>
          <h1 className="mt-0.5 text-3xl font-extrabold leading-tight">
            Vamos <span className="text-orange-500">viajar?</span>
          </h1>
          <p className="mt-1.5 text-xs text-slate-300">
            O próximo destino está mais perto do que você imagina.
          </p>
        </div>
      </section>

      {/* Floating Search Card */}
      <section className="px-4 -mt-14 relative z-20">
        <form
          onSubmit={handleSearch}
          className="bg-white rounded-[20px] p-4 shadow-soft border border-slate-100 space-y-3"
        >
          <div className="flex items-center gap-2 text-sm font-bold text-navy-900">
            <Search className="w-4 h-4 text-orange-500" aria-hidden="true" />
            <h2>Para onde vamos hoje?</h2>
          </div>

          <div className="relative grid grid-cols-1 gap-2.5">
            <div className="rounded-xl bg-surface-bg border border-slate-200/80 pl-3 pr-12 py-2 flex items-center gap-2.5">
              <MapPin className="w-4 h-4 text-navy-900 shrink-0" aria-hidden="true" />
              <div className="flex-1 min-w-0">
                <label htmlFor="origin-select" className="block text-[10px] font-semibold uppercase tracking-wide text-ink-secondary">
                  De onde você sai?
                </label>
                <select
                  id="origin-select"
                  value={originCity}
                  onChange={(e) => setOriginCity(e.target.value)}
                  className="w-full bg-transparent text-sm font-semibold text-navy-900 focus:outline-none truncate"
                >
                  {cities.map((c) => (
                    <option key={c} value={c}>
                      {c}
                    </option>
                  ))}
                </select>
              </div>
            </div>

            <button
              type="button"
              onClick={handleSwap}
              aria-label="Inverter origem e destino"
              className="absolute right-2.5 top-1/2 -translate-y-1/2 z-10 size-10 rounded-full bg-white border border-slate-200 shadow-sm flex items-center justify-center text-navy-900 hover:text-orange-500 active:scale-95 transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-500"
            >
              <ArrowLeftRight className="w-4 h-4" />
            </button>

            <div className="rounded-xl bg-surface-bg border border-slate-200/80 pl-3 pr-12 py-2 flex items-center gap-2.5">
              <MapPin className="w-4 h-4 text-orange-500 shrink-0" aria-hidden="true" />
              <div className="flex-1 min-w-0">
                <label htmlFor="dest-select" className="block text-[10px] font-semibold uppercase tracking-wide text-ink-secondary">
                  Para onde você vai?
                </label>
                <select
                  id="dest-select"
                  value={destinationCity}
                  onChange={(e) => setDestinationCity(e.target.value)}
                  className="w-full bg-transparent text-sm font-semibold text-navy-900 focus:outline-none truncate"
                >
                  {cities.map((c) => (
                    <option key={c} value={c}>
                      {c}
                    </option>
                  ))}
                </select>
              </div>
            </div>
          </div>

          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => setTravelDate(todayKey)}
              className={`px-3 py-1.5 rounded-full text-[11px] font-semibold transition ${
                travelDate === todayKey
                  ? 'bg-navy-900 text-white'
                  : 'bg-surface-bg text-ink-secondary hover:text-navy-900'
              }`}
            >
              Hoje
            </button>
            <button
              type="button"
              onClick={() => setTravelDate(tomorrowKey)}
              className={`px-3 py-1.5 rounded-full text-[11px] font-semibold transition ${
                travelDate === tomorrowKey
                  ? 'bg-navy-900 text-white'
                  : 'bg-surface-bg text-ink-secondary hover:text-navy-900'
              }`}
            >
              Amanhã
            </button>
          </div>

          <div className="grid grid-cols-2 gap-2.5">
            <div className="rounded-xl bg-surface-bg border border-slate-200/80 px-3 py-2 flex items-center gap-2">
              <Calendar className="w-4 h-4 text-navy-900 shrink-0" aria-hidden="true" />
              <div className="flex-1 min-w-0">
                <label htmlFor="travel-date" className="block text-[10px] font-semibold uppercase tracking-wide text-ink-secondary">
                  Data da viagem
                </label>
                <input
                  id="travel-date"
                  type="date"
                  value={travelDate}
                  min={getSaoPauloDateKey(new Date().toISOString())}
                  onChange={(e) => setTravelDate(e.target.value)}
                  className="w-full bg-transparent text-xs font-semibold text-navy-900 focus:outline-none tabular-nums"
                />
              </div>
            </div>

            <div className="rounded-xl bg-surface-bg border border-slate-200/80 px-3 py-2 flex items-center gap-2">
              <Users className="w-4 h-4 text-navy-900 shrink-0" aria-hidden="true" />
              <div className="flex-1 min-w-0">
                <label htmlFor="passengers-count" className="block text-[10px] font-semibold uppercase tracking-wide text-ink-secondary">
                  Passageiros
                </label>
                <select
                  id="passengers-count"
                  value={passengersCount}
                  onChange={(e) => setPassengersCount(Number(e.target.value))}
                  className="w-full bg-transparent text-xs font-semibold text-navy-900 focus:outline-none tabular-nums"
                >
                  {[1, 2, 3, 4, 5].map((n) => (
                    <option key={n} value={n}>
                      {n} {n === 1 ? 'passageiro' : 'passageiros'}
                    </option>
                  ))}
                </select>
              </div>
            </div>
          </div>

          {formError && (
            <p role="alert" className="text-xs font-medium text-rose-600">
              {formError}
            </p>
          )}

          <Button type="submit" fullWidth>
            <Search className="w-4 h-4" />
            <span>Buscar viagens</span>
          </Button>
        </form>
      </section>

      {/* Popular Destinations */}
      <section className="mt-6 px-4">
        <div className="flex items-center justify-between mb-3">
          <h2 className="text-base font-bold text-navy-900">Destinos populares</h2>
          <div className="flex items-center gap-1.5">
            <button
              type="button"
              onClick={() => scrollCarousel(-1)}
              aria-label="Rolar destinos para a esquerda"
              className="size-8 rounded-full bg-white border border-slate-200 flex items-center justify-center text-navy-900 hover:border-orange-500 hover:text-orange-500 transition"
            >
              <ChevronLeft className="w-4 h-4" />
            </button>
            <button
              type="button"
              onClick={() => scrollCarousel(1)}
              aria-label="Rolar destinos para a direita"
              className="size-8 rounded-full bg-white border border-slate-200 flex items-center justify-center text-navy-900 hover:border-orange-500 hover:text-orange-500 transition"
            >
              <ChevronRight className="w-4 h-4" />
            </button>
          </div>
        </div>

        <div
          ref={carouselRef}
          onMouseDown={handleMouseDown}
          onMouseMove={handleMouseMove}
          onMouseUp={stopDrag}
          onMouseLeave={stopDrag}
          className="flex gap-3 overflow-x-auto no-scrollbar pb-1 cursor-grab active:cursor-grabbing select-none"
        >
          {POPULAR_DESTINATIONS.map((dest) => (
            <button
              key={dest.city}
              type="button"
              onClick={() => {
                if (dragState.current.moved) return;
                quickSearch(dest.origin, dest.city);
              }}
              className="relative shrink-0 w-40 h-32 rounded-2xl overflow-hidden shadow-soft text-left group focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-500"
            >
              <SmartImage
                basePath={dest.image}
                alt={`${dest.city}, ${dest.state}`}
                draggable={false}
                className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300 pointer-events-none"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-[#071320]/95 via-[#071320]/65 via-50% to-transparent" />
              <div className="absolute inset-x-0 bottom-0 p-2.5 text-white drop-shadow-[0_1px_2px_rgba(0,0,0,0.75)]">
                <p className="text-xs font-extrabold leading-tight truncate text-white">{dest.city}</p>
                <p className="text-[10px] font-medium text-slate-100 flex items-center gap-1 mt-0.5">
                  <MapPin className="w-2.5 h-2.5 text-orange-400 shrink-0" />
                  <span>{dest.state}</span>
                  <span className="text-slate-300">•</span>
                  <span className="truncate font-semibold text-white">{dest.priceHint}</span>
                </p>
              </div>
            </button>
          ))}
        </div>
      </section>

      {/* Next Trip */}
      <section className="mt-6 px-4 pb-4">
        <div className="flex items-center justify-between mb-3">
          <h2 className="text-base font-bold text-navy-900">Sua próxima viagem</h2>
          <button
            type="button"
            onClick={() => navigate('/my-trips')}
            className="text-xs font-semibold text-navy-900 inline-flex items-center gap-0.5 hover:text-orange-500"
          >
            <span>Ver todas</span>
            <ChevronRight className="w-3.5 h-3.5" />
          </button>
        </div>

        {nextTicket ? (
          <div className="bg-white rounded-2xl p-3.5 shadow-soft border border-slate-100 flex items-center gap-3">
            <SmartImage
              basePath="/assets/banana/banana-bus-hero"
              alt="Veículo da próxima viagem"
              className="w-20 h-20 rounded-xl object-cover shrink-0"
            />
            <div className="flex-1 min-w-0">
              <div className="flex items-center justify-between gap-2">
                <p className="text-xs font-bold text-navy-900 truncate">
                  {nextTicket.originCity} &rarr; {nextTicket.destinationCity}
                </p>
                <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-50 text-emerald-700 text-[10px] font-semibold shrink-0">
                  <CheckCircle2 className="w-3 h-3" />
                  Confirmada
                </span>
              </div>
              <div className="mt-1.5 flex flex-wrap items-center gap-x-3 gap-y-1 text-[11px] text-ink-secondary tabular-nums">
                <span className="inline-flex items-center gap-1">
                  <Calendar className="w-3 h-3" />
                  {formatDateSP(nextTicket.departsAt)}
                </span>
                <span className="inline-flex items-center gap-1">
                  <Clock className="w-3 h-3" />
                  {formatTimeSP(nextTicket.departsAt)}
                </span>
                <span>Poltrona {nextTicket.seatLabel}</span>
              </div>
              <div className="mt-2.5 flex justify-end">
                <button
                  type="button"
                  onClick={() => navigate(`/tickets/${nextTicket.id}`)}
                  className="inline-flex items-center gap-1 px-3.5 py-1.5 rounded-full border border-orange-500 text-orange-500 text-xs font-bold hover:bg-orange-500 hover:text-white transition"
                >
                  <span>Ver passagem</span>
                  <ChevronRight className="w-3.5 h-3.5" />
                </button>
              </div>
            </div>
          </div>
        ) : (
          <div className="bg-white rounded-2xl p-5 shadow-soft border border-slate-100 text-center">
            <p className="text-sm font-semibold text-navy-900">Nenhuma viagem agendada</p>
            <p className="mt-1 text-xs text-ink-secondary">
              Use a busca acima para encontrar sua próxima rota em segundos.
            </p>
          </div>
        )}
      </section>
    </MobileShell>
  );
}
