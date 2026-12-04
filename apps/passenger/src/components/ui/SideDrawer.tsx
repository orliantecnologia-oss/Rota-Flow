import React, { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  X,
  Home,
  Search,
  Briefcase,
  HelpCircle,
  User,
  MessageCircle,
  LogOut,
  LogIn,
  ChevronRight,
} from 'lucide-react';
import { RotaFlowLogo } from './RotaFlowLogo';
import { useAuth } from '../../services/authContext';
import { useTenantTheme } from '../../theme/ThemeProvider';

interface SideDrawerProps {
  open: boolean;
  onClose: () => void;
}

export function SideDrawer({ open, onClose }: SideDrawerProps) {
  const navigate = useNavigate();
  const { user, logout } = useAuth();
  const { settings } = useTenantTheme();

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [open, onClose]);

  if (!open) return null;

  const goTo = (path: string) => {
    onClose();
    navigate(path);
  };

  const initials = user
    ? user.fullName
        .split(' ')
        .slice(0, 2)
        .map((n) => n[0])
        .join('')
    : 'RF';

  return (
    <div
      className="fixed inset-0 z-50 flex justify-center"
      role="dialog"
      aria-modal="true"
      aria-label="Menu lateral"
    >
      <div className="w-full max-w-md relative flex">
        {/* Backdrop */}
        <button
          type="button"
          aria-label="Fechar menu"
          onClick={onClose}
          className="fixed inset-0 bg-navy-900/50 backdrop-blur-[2px] transition-opacity"
        />

        {/* Drawer Panel */}
        <aside className="relative z-10 w-[82%] max-w-[310px] h-dvh bg-white shadow-2xl flex flex-col justify-between overflow-y-auto">
          <div>
            {/* Drawer Header */}
            <div className="bg-navy-900 text-white px-5 pt-5 pb-6 rounded-br-[28px]">
              <div className="flex items-center justify-between">
                <RotaFlowLogo variant="light" size="sm" />
                <button
                  type="button"
                  onClick={onClose}
                  aria-label="Fechar menu lateral"
                  className="size-10 rounded-full bg-white/10 hover:bg-white/20 flex items-center justify-center text-white transition"
                >
                  <X className="w-5 h-5" />
                </button>
              </div>

              <div className="mt-5 flex items-center gap-3">
                <div className="size-12 rounded-full bg-orange-500 text-white flex items-center justify-center font-extrabold text-sm shrink-0 shadow">
                  {initials}
                </div>
                <div className="min-w-0">
                  <p className="text-sm font-bold truncate">
                    {user ? user.fullName : 'Visitante'}
                  </p>
                  <p className="text-xs text-slate-300 truncate">
                    {user ? user.email : 'Entre para gerenciar suas viagens'}
                  </p>
                </div>
              </div>
            </div>

            {/* Menu Links */}
            <nav aria-label="Menu do passageiro" className="px-3 py-4 space-y-1">
              {[
                { label: 'Início', icon: Home, path: '/home' },
                { label: 'Buscar passagens', icon: Search, path: '/home' },
                { label: 'Minhas viagens', icon: Briefcase, path: '/my-trips' },
                { label: 'Central de ajuda', icon: HelpCircle, path: '/help' },
                { label: 'Minha conta', icon: User, path: '/profile' },
              ].map(({ label, icon: Icon, path }) => (
                <button
                  key={label}
                  type="button"
                  onClick={() => goTo(path)}
                  className="w-full min-h-[46px] px-3.5 rounded-xl flex items-center justify-between text-sm font-semibold text-navy-900 hover:bg-surface-bg active:scale-[0.99] transition"
                >
                  <span className="flex items-center gap-3">
                    <Icon className="w-4 h-4 text-navy-900/80" aria-hidden="true" />
                    <span>{label}</span>
                  </span>
                  <ChevronRight className="w-4 h-4 text-ink-secondary" aria-hidden="true" />
                </button>
              ))}

              <a
                href={`https://wa.me/${settings.supportWhatsapp}`}
                target="_blank"
                rel="noreferrer"
                onClick={onClose}
                className="w-full min-h-[46px] px-3.5 rounded-xl flex items-center justify-between text-sm font-semibold text-navy-900 hover:bg-surface-bg transition"
              >
                <span className="flex items-center gap-3">
                  <MessageCircle className="w-4 h-4 text-emerald-600" aria-hidden="true" />
                  <span>Atendimento WhatsApp</span>
                </span>
                <ChevronRight className="w-4 h-4 text-ink-secondary" aria-hidden="true" />
              </a>
            </nav>
          </div>

          {/* Drawer Footer */}
          <div className="px-4 py-4 border-t border-slate-100 space-y-3">
            {user ? (
              <button
                type="button"
                onClick={() => {
                  logout();
                  onClose();
                  navigate('/login');
                }}
                className="w-full min-h-[44px] px-3.5 rounded-xl flex items-center gap-2.5 text-xs font-bold text-rose-600 hover:bg-rose-50 transition"
              >
                <LogOut className="w-4 h-4" />
                <span>Sair da conta</span>
              </button>
            ) : (
              <button
                type="button"
                onClick={() => goTo('/login')}
                className="w-full min-h-[44px] px-3.5 rounded-xl bg-orange-500 text-white flex items-center justify-center gap-2 text-xs font-bold shadow-cta"
              >
                <LogIn className="w-4 h-4" />
                <span>Entrar ou criar conta</span>
              </button>
            )}
            <p className="text-[11px] text-ink-secondary text-center">
              RotaFlow • Mobilidade Rodoviária
            </p>
          </div>
        </aside>
      </div>
    </div>
  );
}
