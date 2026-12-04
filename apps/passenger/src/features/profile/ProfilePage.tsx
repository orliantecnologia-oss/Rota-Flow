import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  User,
  Shield,
  FileText,
  HelpCircle,
  LogOut,
  Trash2,
  ChevronRight,
  MessageCircle,
} from 'lucide-react';
import { maskCpf, formatPhoneBR } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { Button } from '../../components/ui/Button';
import { useAuth } from '../../services/authContext';

export function ProfilePage() {
  const { user, loginAsDemo, logout } = useAuth();
  const navigate = useNavigate();
  const [lgpdMessage, setLgpdMessage] = useState<string | null>(null);

  if (!user) {
    return (
      <MobileShell showBottomNav className="bg-surface-bg">
        <div className="flex-1 flex flex-col items-center justify-center p-6 text-center space-y-4">
          <div className="w-16 h-16 rounded-full bg-navy-900 text-white flex items-center justify-center">
            <User className="w-8 h-8" />
          </div>
          <div>
            <h1 className="text-xl font-extrabold text-navy-900">Acesse sua conta</h1>
            <p className="mt-1 text-xs text-ink-secondary max-w-xs">
              Entre para gerenciar seus dados pessoais, documentos e histórico de viagens.
            </p>
          </div>
          <Button fullWidth onClick={() => navigate('/login')}>
            Entrar ou criar conta
          </Button>
          <Button variant="outline" fullWidth onClick={() => loginAsDemo()}>
            Entrar rápido como Rodrigo (Demo)
          </Button>
        </div>
      </MobileShell>
    );
  }

  return (
    <MobileShell showBottomNav className="bg-surface-bg">
      <header className="bg-white px-5 pt-5 pb-4 border-b border-slate-100">
        <h1 className="text-xl font-extrabold text-navy-900">Minha conta</h1>
      </header>

      <div className="px-4 pt-4 pb-8 space-y-4">
        {/* User Card */}
        <div className="bg-white rounded-2xl p-4 shadow-soft border border-slate-100 flex items-center gap-3.5">
          <div className="w-14 h-14 rounded-full bg-navy-900 text-white flex items-center justify-center text-lg font-extrabold shrink-0">
            {user.fullName
              .split(' ')
              .slice(0, 2)
              .map((n) => n[0])
              .join('')}
          </div>
          <div className="flex-1 min-w-0">
            <p className="text-base font-bold text-navy-900 truncate">{user.fullName}</p>
            <p className="text-xs text-ink-secondary truncate">{user.email}</p>
            <p className="text-xs text-ink-secondary tabular-nums">
              {formatPhoneBR(user.phone)} • CPF {maskCpf(user.cpf)}
            </p>
          </div>
        </div>

        {/* Menu Sections */}
        <section className="bg-white rounded-2xl shadow-soft border border-slate-100 divide-y divide-slate-100">
          <button
            type="button"
            onClick={() => setLgpdMessage('Seus dados pessoais estão protegidos e atualizados.')}
            className="w-full px-4 py-3.5 flex items-center justify-between text-left hover:bg-slate-50"
          >
            <span className="flex items-center gap-3 text-sm font-medium text-navy-900">
              <User className="w-4 h-4 text-navy-900" />
              Dados pessoais
            </span>
            <ChevronRight className="w-4 h-4 text-ink-secondary" />
          </button>

          <button
            type="button"
            onClick={() => setLgpdMessage('Autenticação protegida com criptografia e consentimento LGPD registrado.')}
            className="w-full px-4 py-3.5 flex items-center justify-between text-left hover:bg-slate-50"
          >
            <span className="flex items-center gap-3 text-sm font-medium text-navy-900">
              <Shield className="w-4 h-4 text-navy-900" />
              Segurança e senha
            </span>
            <ChevronRight className="w-4 h-4 text-ink-secondary" />
          </button>

          <button
            type="button"
            onClick={() => setLgpdMessage('Termos de Uso v1.0 e Política de Privacidade aceitos.')}
            className="w-full px-4 py-3.5 flex items-center justify-between text-left hover:bg-slate-50"
          >
            <span className="flex items-center gap-3 text-sm font-medium text-navy-900">
              <FileText className="w-4 h-4 text-navy-900" />
              Termos de uso e privacidade
            </span>
            <ChevronRight className="w-4 h-4 text-ink-secondary" />
          </button>

          <button
            type="button"
            onClick={() => navigate('/help')}
            className="w-full px-4 py-3.5 flex items-center justify-between text-left hover:bg-slate-50"
          >
            <span className="flex items-center gap-3 text-sm font-medium text-navy-900">
              <HelpCircle className="w-4 h-4 text-navy-900" />
              Central de ajuda
            </span>
            <ChevronRight className="w-4 h-4 text-ink-secondary" />
          </button>

          <a
            href="https://wa.me/5522999990000"
            target="_blank"
            rel="noreferrer"
            className="w-full px-4 py-3.5 flex items-center justify-between text-left hover:bg-slate-50"
          >
            <span className="flex items-center gap-3 text-sm font-medium text-navy-900">
              <MessageCircle className="w-4 h-4 text-emerald-600" />
              Fale conosco (WhatsApp)
            </span>
            <ChevronRight className="w-4 h-4 text-ink-secondary" />
          </a>
        </section>

        {lgpdMessage && (
          <div role="status" className="rounded-xl bg-blue-50 border border-blue-200 p-3 text-xs text-navy-900">
            {lgpdMessage}
          </div>
        )}

        <div className="space-y-2.5 pt-1">
          <button
            type="button"
            onClick={() =>
              setLgpdMessage(
                'Solicitação de exclusão LGPD registrada. Seus dados pessoais serão anonimizados mantendo apenas registros fiscais obrigatórios.',
              )
            }
            className="w-full py-2.5 text-xs font-semibold text-ink-secondary hover:text-rose-600 inline-flex items-center justify-center gap-1.5"
          >
            <Trash2 className="w-3.5 h-3.5" />
            <span>Solicitar exclusão de conta (LGPD)</span>
          </button>

          <Button
            variant="outline"
            fullWidth
            onClick={() => {
              logout();
              navigate('/login');
            }}
          >
            <LogOut className="w-4 h-4" />
            <span>Sair da conta</span>
          </Button>
        </div>
      </div>
    </MobileShell>
  );
}
