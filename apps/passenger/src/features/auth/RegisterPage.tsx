import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { User, CreditCard, Mail, Phone, Lock, Eye, EyeOff, ArrowRight } from 'lucide-react';
import { formatCpf, formatPhoneBR, RegisterUserSchema, type RegisterUserInput } from '@rotaflow/shared';
import { MobileShell } from '../../components/ui/MobileShell';
import { PageHeader } from '../../components/ui/PageHeader';
import { Button } from '../../components/ui/Button';
import { api } from '../../services/api';
import { useAuth } from '../../services/authContext';

export function RegisterPage() {
  const [showPass, setShowPass] = useState(false);
  const [serverError, setServerError] = useState<string | null>(null);
  const { setUser } = useAuth();
  const navigate = useNavigate();

  const {
    register,
    handleSubmit,
    setValue,
    formState: { errors, isSubmitting },
  } = useForm<RegisterUserInput>({
    resolver: zodResolver(RegisterUserSchema),
  });

  const onSubmit = async (data: RegisterUserInput) => {
    setServerError(null);
    try {
      const created = await api.register({
        fullName: data.fullName,
        cpf: data.cpf,
        email: data.email,
        phone: data.phone,
      });
      setUser(created);
      navigate('/home', { replace: true });
    } catch (err) {
      setServerError(err instanceof Error ? err.message : 'Erro ao criar conta.');
    }
  };

  return (
    <MobileShell className="bg-white">
      <PageHeader showLogo />

      <div className="px-6 pt-5 pb-8">
        <h1 className="text-2xl font-extrabold text-navy-900">Crie sua conta.</h1>
        <p className="mt-1 text-sm text-ink-secondary">
          Cadastre-se para reservar suas próximas viagens.
        </p>
        <div className="mt-3 w-10 h-1 rounded-full bg-orange-500" />

        <form onSubmit={handleSubmit(onSubmit)} className="mt-6 space-y-3.5" noValidate>
          {serverError && (
            <div role="alert" className="rounded-xl bg-rose-50 border border-rose-200 px-3.5 py-2.5 text-xs text-rose-700">
              {serverError}
            </div>
          )}

          <div>
            <label htmlFor="fullName" className="sr-only">Nome completo</label>
            <div className="relative">
              <User className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="fullName"
                placeholder="Nome completo"
                {...register('fullName')}
                className="w-full min-h-[48px] pl-11 pr-4 rounded-xl bg-surface-bg border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
            </div>
            {errors.fullName && <p className="mt-1 text-xs text-rose-600">{errors.fullName.message}</p>}
          </div>

          <div>
            <label htmlFor="cpf" className="sr-only">CPF</label>
            <div className="relative">
              <CreditCard className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="cpf"
                inputMode="numeric"
                placeholder="CPF"
                {...register('cpf', {
                  onChange: (e) => setValue('cpf', formatCpf(e.target.value)),
                })}
                className="w-full min-h-[48px] pl-11 pr-4 rounded-xl bg-surface-bg border border-slate-200 text-sm tabular-nums focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
            </div>
            {errors.cpf && <p className="mt-1 text-xs text-rose-600">{errors.cpf.message}</p>}
          </div>

          <div>
            <label htmlFor="email" className="sr-only">E-mail</label>
            <div className="relative">
              <Mail className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="email"
                type="email"
                placeholder="E-mail"
                {...register('email')}
                className="w-full min-h-[48px] pl-11 pr-4 rounded-xl bg-surface-bg border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
            </div>
            {errors.email && <p className="mt-1 text-xs text-rose-600">{errors.email.message}</p>}
          </div>

          <div>
            <label htmlFor="phone" className="sr-only">Telefone com DDD</label>
            <div className="relative">
              <Phone className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="phone"
                inputMode="tel"
                placeholder="Telefone com DDD"
                {...register('phone', {
                  onChange: (e) => setValue('phone', formatPhoneBR(e.target.value)),
                })}
                className="w-full min-h-[48px] pl-11 pr-4 rounded-xl bg-surface-bg border border-slate-200 text-sm tabular-nums focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
            </div>
            {errors.phone && <p className="mt-1 text-xs text-rose-600">{errors.phone.message}</p>}
          </div>

          <div>
            <label htmlFor="reg-password" className="sr-only">Senha</label>
            <div className="relative">
              <Lock className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="reg-password"
                type={showPass ? 'text' : 'password'}
                placeholder="Senha"
                {...register('password')}
                className="w-full min-h-[48px] pl-11 pr-12 rounded-xl bg-surface-bg border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
              <button
                type="button"
                onClick={() => setShowPass((v) => !v)}
                aria-label={showPass ? 'Ocultar senha' : 'Mostrar senha'}
                className="w-11 h-11 absolute right-1 top-1/2 -translate-y-1/2 flex items-center justify-center text-ink-secondary"
              >
                {showPass ? <EyeOff className="w-5 h-5" /> : <Eye className="w-5 h-5" />}
              </button>
            </div>
            {errors.password && <p className="mt-1 text-xs text-rose-600">{errors.password.message}</p>}
          </div>

          <div>
            <label htmlFor="confirmPassword" className="sr-only">Confirmar senha</label>
            <div className="relative">
              <Lock className="w-5 h-5 text-navy-900/60 absolute left-3.5 top-1/2 -translate-y-1/2" />
              <input
                id="confirmPassword"
                type={showPass ? 'text' : 'password'}
                placeholder="Confirmar senha"
                {...register('confirmPassword')}
                className="w-full min-h-[48px] pl-11 pr-4 rounded-xl bg-surface-bg border border-slate-200 text-sm focus:outline-none focus:ring-2 focus:ring-orange-500"
              />
            </div>
            {errors.confirmPassword && (
              <p className="mt-1 text-xs text-rose-600">{errors.confirmPassword.message}</p>
            )}
          </div>

          <label className="flex items-start gap-2.5 pt-1 cursor-pointer">
            <input
              type="checkbox"
              {...register('acceptedTerms')}
              className="mt-0.5 w-5 h-5 rounded border-slate-300 text-orange-500 focus:ring-orange-500"
            />
            <span className="text-xs text-ink-secondary leading-relaxed">
              Li e aceito os <strong className="text-navy-900 underline">Termos de Uso</strong> e a{' '}
              <strong className="text-navy-900 underline">Política de Privacidade</strong>.
            </span>
          </label>
          {errors.acceptedTerms && (
            <p className="text-xs text-rose-600">{errors.acceptedTerms.message}</p>
          )}

          <div className="pt-2">
            <Button type="submit" fullWidth loading={isSubmitting}>
              <span>Criar minha conta</span>
              <ArrowRight className="w-4 h-4" />
            </Button>
          </div>
        </form>

        <p className="mt-6 text-center text-sm text-ink-secondary">
          Já possui cadastro?{' '}
          <Link to="/login" className="font-bold text-navy-900 underline underline-offset-2 hover:text-orange-500">
            Fazer login
          </Link>
        </p>
      </div>
    </MobileShell>
  );
}
