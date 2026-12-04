import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import { MobileShell } from '../../components/ui/MobileShell';
import { RotaFlowLogo } from '../../components/ui/RotaFlowLogo';
import { Button } from '../../components/ui/Button';
import { SmartImage } from '../../components/ui/SmartImage';

const SLIDES = [
  {
    image: '/assets/banana/banana-bus-hero',
    alt: 'Ônibus executivo RotaFlow viajando por estrada brasileira',
    titleStart: 'Sua viagem começa com ',
    titleHighlight: 'um toque.',
    description: 'Encontre destinos, consulte horários e garanta sua passagem sem sair de casa.',
    cta: 'Continuar',
  },
  {
    image: '/assets/banana/banana-onboarding-seats',
    alt: 'Mapa de poltronas com assento selecionado em laranja',
    titleStart: 'Você escolhe ',
    titleHighlight: 'onde viajar.',
    description: 'Selecione sua poltrona no mapa interativo e viaje com muito mais tranquilidade.',
    cta: 'Continuar',
  },
  {
    image: '/assets/banana/banana-onboarding-ticket',
    alt: 'Smartphone exibindo bilhete digital com QR Code',
    titleStart: 'Sua passagem sempre ',
    titleHighlight: 'com você.',
    description: 'Pague com Pix e tenha seu bilhete digital pronto para embarcar em segundos.',
    cta: 'Começar agora',
  },
] as const;

export function OnboardingPage() {
  const [step, setStep] = useState(0);
  const navigate = useNavigate();
  const current = SLIDES[step]!;

  const finish = () => {
    localStorage.setItem('rotaflow_onboarding_seen', 'true');
    navigate('/home', { replace: true });
  };

  const handleNext = () => {
    if (step < SLIDES.length - 1) {
      setStep((s) => s + 1);
    } else {
      finish();
    }
  };

  return (
    <MobileShell hideDemoBanner className="bg-white">
      <div className="flex-1 flex flex-col justify-between pb-8">
        <div>
          {/* Top bar */}
          <div className="flex items-center justify-between px-5 pt-5 pb-3">
            <RotaFlowLogo size="sm" variant="dark" />
            <button
              type="button"
              onClick={finish}
              className="min-h-[44px] px-3 text-sm font-semibold text-navy-900 hover:text-orange-500 transition-colors"
            >
              Pular &rsaquo;
            </button>
          </div>

          {/* Illustration */}
          <div className="px-4 mt-2">
            <div className="rounded-[24px] overflow-hidden shadow-soft bg-white aspect-[4/3]">
              <SmartImage
                basePath={current.image}
                alt={current.alt}
                className={`w-full h-full ${
                  current.image.includes('seats') ? 'object-contain p-2' : 'object-cover'
                }`}
              />
            </div>
          </div>

          {/* Copy */}
          <div className="px-7 mt-8 text-center">
            <h1 className="text-3xl font-extrabold text-navy-900 leading-tight tracking-tight">
              {current.titleStart}
              <span className="text-orange-500">{current.titleHighlight}</span>
            </h1>
            <p className="mt-4 text-sm text-ink-secondary leading-relaxed max-w-xs mx-auto">
              {current.description}
            </p>
          </div>
        </div>

        {/* Footer controls */}
        <div className="px-6 mt-8 flex flex-col items-center gap-5">
          <div className="flex items-center gap-2" role="tablist" aria-label="Etapas de apresentação">
            {SLIDES.map((_, idx) => (
              <button
                key={idx}
                type="button"
                aria-label={`Ir para etapa ${idx + 1}`}
                aria-selected={idx === step}
                onClick={() => setStep(idx)}
                className={`h-2.5 rounded-full transition-all ${
                  idx === step ? 'w-7 bg-orange-500' : 'w-2.5 bg-slate-300'
                }`}
              />
            ))}
          </div>

          <Button fullWidth onClick={handleNext}>
            <span>{current.cta}</span>
            <ArrowRight className="w-4 h-4" />
          </Button>
        </div>
      </div>
    </MobileShell>
  );
}
