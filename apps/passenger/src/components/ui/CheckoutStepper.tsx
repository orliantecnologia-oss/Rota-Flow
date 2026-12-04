import React from 'react';

interface CheckoutStepperProps {
  currentStep: 1 | 2 | 3 | 4;
}

const STEPS = [
  { step: 1, label: 'Poltronas' },
  { step: 2, label: 'Passageiros' },
  { step: 3, label: 'Resumo' },
  { step: 4, label: 'Pix' },
] as const;

export function CheckoutStepper({ currentStep }: CheckoutStepperProps) {
  return (
    <nav aria-label="Progresso da compra" className="bg-white border-b border-slate-100 px-4 py-2.5">
      <ol className="grid grid-cols-4 gap-1.5">
        {STEPS.map(({ step, label }) => {
          const isDone = step < currentStep;
          const isCurrent = step === currentStep;
          return (
            <li key={step} className="flex flex-col items-center gap-1">
              <div
                className={`h-1.5 w-full rounded-full transition-colors ${
                  isCurrent ? 'bg-orange-500' : isDone ? 'bg-navy-900' : 'bg-slate-200'
                }`}
              />
              <span
                className={`text-[10px] font-semibold tracking-tight ${
                  isCurrent
                    ? 'text-orange-600'
                    : isDone
                      ? 'text-navy-900'
                      : 'text-ink-secondary'
                }`}
              >
                {label}
              </span>
            </li>
          );
        })}
      </ol>
    </nav>
  );
}
