import React from 'react';
import { ShieldCheck } from 'lucide-react';
import { useTenantTheme } from '../../theme/ThemeProvider';

export function DemoBanner() {
  const { isDemoMode } = useTenantTheme();
  if (!isDemoMode) return null;

  return (
    <div
      role="status"
      className="bg-navy-900 text-slate-200 text-[11px] font-medium px-3 py-1.5 flex items-center justify-center gap-1.5 border-b border-white/10"
    >
      <ShieldCheck className="w-3.5 h-3.5 text-orange-500 shrink-0" aria-hidden="true" />
      <span>Ambiente de demonstração — nenhum pagamento real é processado</span>
    </div>
  );
}
