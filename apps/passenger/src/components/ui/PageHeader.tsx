import React from 'react';
import { useNavigate } from 'react-router-dom';
import { ChevronLeft } from 'lucide-react';
import { RotaFlowLogo } from './RotaFlowLogo';

interface PageHeaderProps {
  title?: string;
  subtitle?: string;
  showLogo?: boolean;
  rightSlot?: React.ReactNode;
  onBack?: () => void;
}

export function PageHeader({ title, subtitle, showLogo = false, rightSlot, onBack }: PageHeaderProps) {
  const navigate = useNavigate();

  return (
    <header className="sticky top-0 z-30 bg-white/95 backdrop-blur border-b border-slate-100 px-4 py-3">
      <div className="flex items-center justify-between gap-2 min-h-[44px]">
        <button
          type="button"
          onClick={() => (onBack ? onBack() : navigate(-1))}
          aria-label="Voltar"
          className="w-11 h-11 -ml-2 rounded-full flex items-center justify-center text-navy-900 hover:bg-slate-100 active:scale-95 transition focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-500"
        >
          <ChevronLeft className="w-6 h-6" />
        </button>

        <div className="flex-1 flex flex-col items-center text-center min-w-0">
          {showLogo ? (
            <RotaFlowLogo size="sm" variant="dark" />
          ) : (
            title && <h1 className="text-base font-bold text-navy-900 truncate">{title}</h1>
          )}
          {subtitle && <p className="text-xs text-ink-secondary truncate">{subtitle}</p>}
        </div>

        <div className="w-11 flex items-center justify-end">{rightSlot}</div>
      </div>
    </header>
  );
}
