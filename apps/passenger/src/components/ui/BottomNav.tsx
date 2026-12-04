import React from 'react';
import { NavLink } from 'react-router-dom';
import { Home, Ticket, HelpCircle, User } from 'lucide-react';

const NAV_ITEMS = [
  { to: '/home', label: 'Início', icon: Home },
  { to: '/my-trips', label: 'Viagens', icon: Ticket },
  { to: '/help', label: 'Ajuda', icon: HelpCircle },
  { to: '/profile', label: 'Conta', icon: User },
] as const;

export function BottomNav() {
  return (
    <nav
      aria-label="Navegação principal"
      className="fixed bottom-0 inset-x-0 z-40 flex justify-center pointer-events-none pb-[env(safe-area-inset-bottom)]"
    >
      <div className="w-full max-w-md px-3 pb-2.5 pointer-events-auto">
        <div className="bg-white/95 backdrop-blur-md border border-slate-200/80 rounded-[24px] shadow-[0_10px_30px_-8px_rgba(16,36,58,0.18)] px-2 py-1.5 grid grid-cols-4 gap-1">
          {NAV_ITEMS.map(({ to, label, icon: Icon }) => (
            <NavLink
              key={to}
              to={to}
              className={({ isActive }) =>
                `min-h-[52px] rounded-[18px] flex flex-col items-center justify-center gap-0.5 text-[11px] transition-all duration-150 active:scale-95 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-500 ${
                  isActive
                    ? 'bg-orange-500/12 text-orange-600 font-bold'
                    : 'text-ink-secondary font-medium hover:text-navy-900 hover:bg-slate-100/70'
                }`
              }
            >
              {({ isActive }) => (
                <>
                  <span
                    className={`px-3 py-1 rounded-full transition-colors ${
                      isActive ? 'bg-orange-500 text-white shadow-sm' : ''
                    }`}
                  >
                    <Icon className="w-4 h-4" strokeWidth={isActive ? 2.4 : 1.9} aria-hidden="true" />
                  </span>
                  <span className="leading-tight">{label}</span>
                </>
              )}
            </NavLink>
          ))}
        </div>
      </div>
    </nav>
  );
}
