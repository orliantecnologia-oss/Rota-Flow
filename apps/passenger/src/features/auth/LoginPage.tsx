import React, { useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { Mail, Lock, Eye, EyeOff, ShieldCheck, ArrowRight } from 'lucide-react';
import { LoginSchema, type LoginInput } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { RotaFlowLogo } from '../../components/ui/RotaFlowLogo';
import { Button } from '../../components/ui/Button';
import { SmartImage } from '../../components/ui/SmartImage';
import { useAuth } from '../../services/authContext';

export function LoginPage() {
  const [showPassword, setShowPassword] = useState(false);
  const [otpNotice, setOtpNotice] = useState<string | null>(null);
  const { loginAsDemo } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const redirectTo = (location.state as { from?: string } | null)?.from ?? '/home';

  const {
    register,
    handleSubmit,
    getValues,
    formState: { errors, isSubmitting },
  } = useForm<LoginInput>({
    resolver: zodResolver(LoginSchema),
    defaultValues: {
      identifier: 'rodrigo@rotaflow.demo',
      password: '******',
    },
  });

  const onSubmit = (data: LoginInput) => {
    loginAsDemo(data.identifier);
    navigate(redirectTo, { replace: true });
  };

  const handleOtpAccess = () => {
    const id = getValues('identifier') || 'rodrigo@rotaflow.demo';
    setOtpNotice(`Código de verificação enviado para ${id}. Acesso demo liberado!`);
    window.setTimeout(() => {
      loginAsDemo(id);
      navigate(redirectTo, { replace: true });
    }, 900);
  };

  return (
    <MobileShell className="bg-white">
      {/* Top Hero */}
      <div className="relative bg-navy-900 text-white px-6 pt-7 pb-10 rounded-b-[32px] overflow-hidden">
        <SmartImage
          basePath="/assets/banana/banana-bus-hero"
          alt=""
          aria-hidden="true"
          className="absolute inset-0 w-full h-full object-cover opacity-25"
        />
        <div className="relative z-10">
          <RotaFlowLogo variant="light" size="md" />
          <h1 className="mt-6 text-3xl font-extrabold leading-tight">
            Bem-vindo <br />
            de volta!
          </h1>
          <p className="mt-2 text-sm text-slate-200 max-w-[240px]">
            Acesse sua conta e continue sua viagem.
          </p>
          <div className="mt-3 w-10 h-1 rounded-full bg-orange-500" />
        </div>
      </div>

      {/* Form */}
      <div className="flex-1 px-6 pt-7 pb-8 flex flex-col justify-between">
        <form onSubmit={handleSubmit(onSubmit)} className="space-y-4" noValidate>
          <div>
            <label htmlFor="identifier" className="block text-xs font-semibold text-navy-900 mb-1.5">
              E-mail ou telefone
            </label>
            <div className="relative">
              <Mail className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="identifier"
                type="text"
                autoComplete="username"
                placeholder="E-mail ou telefone"
                {...register('identifier')}
                className="w-full min-h-[48px] pl-11 pr-4 rounded-xl bg-surface-bg border border-slate-200 text-sm text-navy-900 focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
            </div>
            {errors.identifier && (
              <p className="mt-1 text-xs text-rose-600">{errors.identifier.message}</p>
            )}
          </div>

          <div>
            <label htmlFor="password" className="block text-xs font-semibold text-navy-900 mb-1.5">
              Senha
            </label>
            <div className="relative">
              <Lock className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="password"
                type={showPassword ? 'text' : 'password'}
                autoComplete="current-password"
                placeholder="Senha"
                {...register('password')}
                className="w-full min-h-[48px] pl-11 pr-12 rounded-xl bg-surface-bg border border-slate-200 text-sm text-navy-900 focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
              <button
                type="button"
                onClick={() => setShowPassword((v) => !v)}
                aria-label={showPassword ? 'Ocultar senha' : 'Mostrar senha'}
                className="w-11 h-11 absolute right-1 top-1/2 -translate-y-1/2 flex items-center justify-center text-ink-secondary hover:text-navy-900"
              >
                {showPassword ? <EyeOff className="w-5 h-5" /> : <Eye className="w-5 h-5" />}
              </button>
            </div>
            {errors.password && (
              <p className="mt-1 text-xs text-rose-600">{errors.password.message}</p>
            )}
          </div>

          <div className="flex justify-end">
            <button
              type="button"
              onClick={() => setOtpNotice('Link de recuperação enviado para o seu e-mail cadastrado.')}
              className="text-xs font-semibold text-navy-900 underline underline-offset-2 hover:text-orange-500"
            >
              Esqueci minha senha
            </button>
          </div>

          {otpNotice && (
            <div role="status" className="rounded-xl bg-emerald-50 border border-emerald-200 px-3.5 py-2.5 text-xs text-emerald-800">
              {otpNotice}
            </div>
          )}

          <Button type="submit" fullWidth loading={isSubmitting}>
            <span>Entrar</span>
            <ArrowRight className="w-4 h-4" />
          </Button>

          <div className="flex items-center gap-3 my-4">
            <div className="flex-1 h-px bg-slate-200" />
            <span className="text-xs text-ink-secondary">ou continue com</span>
            <div className="flex-1 h-px bg-slate-200" />
          </div>

          <Button type="button" variant="outline" fullWidth onClick={handleOtpAccess}>
            <ShieldCheck className="w-4 h-4 text-navy-900" />
            <span>Acessar com código de verificação</span>
          </Button>
        </form>

        <p className="mt-6 text-center text-sm text-ink-secondary">
          Ainda não tem uma conta?{' '}
          <Link to="/register" className="font-bold text-navy-900 underline underline-offset-2 hover:text-orange-500">
            Criar conta
          </Link>
        </p>
      </div>
    </MobileShell>
  );
}
