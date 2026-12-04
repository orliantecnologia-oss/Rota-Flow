/**
 * Utilitários de data/hora.
 * Regra permanente: armazenamento em UTC no banco, exibição sempre em America/Sao_Paulo.
 */

export const SAO_PAULO_TIMEZONE = 'America/Sao_Paulo';

export function formatTimeSP(isoUtc: string): string {
  const date = new Date(isoUtc);
  return new Intl.DateTimeFormat('pt-BR', {
    timeZone: SAO_PAULO_TIMEZONE,
    hour: '2-digit',
    minute: '2-digit',
    hour12: false,
  }).format(date);
}

export function formatDateSP(isoUtc: string): string {
  const date = new Date(isoUtc);
  return new Intl.DateTimeFormat('pt-BR', {
    timeZone: SAO_PAULO_TIMEZONE,
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  }).format(date);
}

export function formatLongDateSP(isoUtc: string): string {
  const date = new Date(isoUtc);
  return new Intl.DateTimeFormat('pt-BR', {
    timeZone: SAO_PAULO_TIMEZONE,
    day: 'numeric',
    month: 'long',
  }).format(date);
}

export function formatWeekdaySP(isoUtc: string): string {
  const date = new Date(isoUtc);
  const weekday = new Intl.DateTimeFormat('pt-BR', {
    timeZone: SAO_PAULO_TIMEZONE,
    weekday: 'long',
  }).format(date);
  return weekday.charAt(0).toUpperCase() + weekday.slice(1);
}

export function formatDurationMinutes(minutes: number): string {
  const safe = Math.max(0, Math.round(minutes));
  const h = Math.floor(safe / 60);
  const m = safe % 60;
  if (h === 0) return `${m}min`;
  if (m === 0) return `${h}h`;
  return `${h}h ${String(m).padStart(2, '0')}min`;
}

export function getSaoPauloDateKey(isoUtc: string): string {
  const date = new Date(isoUtc);
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: SAO_PAULO_TIMEZONE,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).formatToParts(date);
  const year = parts.find((p) => p.type === 'year')?.value ?? '2026';
  const month = parts.find((p) => p.type === 'month')?.value ?? '01';
  const day = parts.find((p) => p.type === 'day')?.value ?? '01';
  return `${year}-${month}-${day}`;
}
