import React, { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { MobileShell } from '../../components/ui/MobileShell';
import { RotaFlowLogo } from '../../components/ui/RotaFlowLogo';

export function SplashPage() {
  const navigate = useNavigate();

  useEffect(() => {
    const timer = window.setTimeout(() => {
      const seenOnboarding = localStorage.getItem('rotaflow_onboarding_seen') === 'true';
      navigate(seenOnboarding ? '/home' : '/onboarding', { replace: true });
    }, 1400);
    return () => window.clearTimeout(timer);
  }, [navigate]);

  return (
    <MobileShell hideDemoBanner className="bg-navy-900 text-white">
      <div className="flex-1 flex flex-col items-center justify-between px-8 py-14 relative overflow-hidden">
        <div className="h-8" />

        <div className="flex flex-col items-center text-center z-10">
          <RotaFlowLogo variant="light" size="lg" />
          <p className="mt-5 text-base font-medium text-slate-200 max-w-[230px] leading-relaxed">
            Sua próxima viagem começa <span className="text-orange-500 font-semibold italic">aqui.</span>
          </p>
        </div>

        {/* Loading dots */}
        <div className="flex items-center gap-2.5 z-10" aria-label="Carregando aplicativo">
          <span className="w-2.5 h-2.5 rounded-full bg-orange-500 animate-pulse" />
          <span className="w-2.5 h-2.5 rounded-full bg-slate-500/70 animate-pulse [animation-delay:150ms]" />
          <span className="w-2.5 h-2.5 rounded-full bg-slate-500/50 animate-pulse [animation-delay:300ms]" />
          <span className="w-2.5 h-2.5 rounded-full bg-slate-500/30 animate-pulse [animation-delay:450ms]" />
        </div>

        {/* Subtle road decoration */}
        <svg
          className="absolute bottom-0 inset-x-0 w-full h-56 opacity-20 pointer-events-none"
          viewBox="0 0 400 220"
          fill="none"
          aria-hidden="true"
        >
          <path d="M40 220 C140 120 260 95 400 65" stroke="#3B82F6" strokeWidth="28" />
          <path d="M90 220 C175 135 280 112 400 84" stroke="#60A5FA" strokeWidth="4" strokeDasharray="12 12" />
        </svg>
      </div>
    </MobileShell>
  );
}
