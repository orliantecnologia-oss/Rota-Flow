import React from 'react';
import { BottomNav } from './BottomNav';

interface MobileShellProps {
  children: React.ReactNode;
  showBottomNav?: boolean;
  hideDemoBanner?: boolean;
  className?: string;
}

export function MobileShell({
  children,
  showBottomNav = false,
  className = 'bg-surface-bg',
}: MobileShellProps) {
  return (
    <div className="min-h-dvh bg-slate-200/70 flex justify-center">
      <div
        className={`w-full max-w-md min-h-dvh flex flex-col relative shadow-2xl overflow-x-hidden ${className}`}
      >
        <main className={`flex-1 flex flex-col ${showBottomNav ? 'pb-24' : ''}`}>{children}</main>
        {showBottomNav && <BottomNav />}
      </div>
    </div>
  );
}
