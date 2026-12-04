import React, { createContext, useContext, useEffect, useState } from 'react';
import type { TenantSettings } from '@rotaflow/shared';
import { api } from '../services/api';

interface ThemeContextValue {
  settings: TenantSettings;
  isDemoMode: boolean;
}

const DEFAULT_SETTINGS: TenantSettings = {
  tenantId: '11111111-1111-4111-8111-111111111111',
  branding: {
    brandName: 'RotaFlow',
    tagline: 'Sua próxima viagem começa aqui.',
    primaryColor: '#10243A',
    secondaryColor: '#173D59',
    accentColor: '#F28C38',
    surfaceBgColor: '#F5F7FA',
    logoUrl: null,
  },
  seatHoldMinutes: 10,
  convenienceFeeCents: 0,
  cancellationPolicy: {
    freeCancelHoursBefore: 24,
    retentionPercentAfterFreeWindow: 20,
    cutoffHoursBefore: 2,
    summaryText: 'Cancelamento gratuito até 24h antes. Entre 24h e 2h antes, retenção de 20%.',
  },
  features: {
    online_sales: true,
    seat_selection: true,
    coupons: true,
    loyalty: false,
    boarding: false,
  },
  supportWhatsapp: '5522999990000',
  isDemo: true,
};

const ThemeContext = createContext<ThemeContextValue>({
  settings: DEFAULT_SETTINGS,
  isDemoMode: true,
});

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const [settings, setSettings] = useState<TenantSettings>(DEFAULT_SETTINGS);

  useEffect(() => {
    void api.getTenantSettings().then((loaded) => {
      setSettings(loaded);
      const root = document.documentElement;
      root.style.setProperty('--rf-primary', loaded.branding.primaryColor);
      root.style.setProperty('--rf-secondary', loaded.branding.secondaryColor);
      root.style.setProperty('--rf-accent', loaded.branding.accentColor);
      root.style.setProperty('--rf-surface-bg', loaded.branding.surfaceBgColor);
    });
  }, []);

  return (
    <ThemeContext.Provider value={{ settings, isDemoMode: settings.isDemo }}>
      {children}
    </ThemeContext.Provider>
  );
}

export function useTenantTheme() {
  return useContext(ThemeContext);
}
