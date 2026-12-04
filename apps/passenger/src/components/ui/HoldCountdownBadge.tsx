import React, { useEffect, useState } from 'react';
import { Clock } from 'lucide-react';

interface HoldCountdownBadgeProps {
  expiresAt: string;
  label?: string;
}

export function HoldCountdownBadge({ expiresAt, label = 'Reserva garantida por' }: HoldCountdownBadgeProps) {
  const [secondsLeft, setSecondsLeft] = useState(() =>
    Math.max(0, Math.floor((new Date(expiresAt).getTime() - Date.now()) / 1000)),
  );

  useEffect(() => {
    const update = () => {
      setSecondsLeft(Math.max(0, Math.floor((new Date(expiresAt).getTime() - Date.now()) / 1000)));
    };
    update();
    const id = window.setInterval(update, 1000);
    return () => window.clearInterval(id);
  }, [expiresAt]);

  const mins = String(Math.floor(secondsLeft / 60)).padStart(2, '0');
  const secs = String(secondsLeft % 60).padStart(2, '0');
  const isUrgent = secondsLeft > 0 && secondsLeft <= 120;
  const isExpired = secondsLeft === 0;

  return (
    <div
      role="status"
      aria-live="polite"
      className={`inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold tabular-nums ${
        isExpired
          ? 'bg-rose-100 text-rose-700'
          : isUrgent
            ? 'bg-amber-100 text-amber-800'
            : 'bg-navy-900/5 text-navy-900'
      }`}
    >
      <Clock className="w-3.5 h-3.5 text-orange-500 shrink-0" aria-hidden="true" />
      <span>{isExpired ? 'Tempo de reserva expirado' : `${label} ${mins}:${secs}`}</span>
    </div>
  );
}
