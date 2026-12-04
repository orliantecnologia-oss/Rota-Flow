import { describe, expect, it } from 'vitest';
import {
  assertIntegerCents,
  calculateCancellationRefundCents,
  calculatePercentDiscountCents,
  formatCentsBRL,
  formatCpf,
  formatDurationMinutes,
  formatTimeSP,
  isValidCpf,
  maskCpf,
  SearchTripsInputSchema,
} from '../index.js';

describe('Dinheiro em centavos', () => {
  it('formata centavos em BRL corretamente', () => {
    expect(formatCentsBRL(8990)).toContain('89,90');
    expect(formatCentsBRL(0)).toContain('0,00');
  });

  it('rejeita valores float ou negativos', () => {
    expect(() => assertIntegerCents(89.9)).toThrow();
    expect(() => assertIntegerCents(-100)).toThrow();
    expect(assertIntegerCents(8990)).toBe(8990);
  });

  it('calcula desconto percentual em centavos inteiros', () => {
    expect(calculatePercentDiscountCents(8990, 10)).toBe(899);
  });

  it('aplica política de cancelamento corretamente', () => {
    const policy = {
      freeCancelHoursBefore: 24,
      retentionPercentAfterFreeWindow: 20,
      cutoffHoursBefore: 2,
    };

    expect(calculateCancellationRefundCents(10000, 30, policy)).toEqual({
      allowed: true,
      retentionCents: 0,
      refundCents: 10000,
    });

    expect(calculateCancellationRefundCents(10000, 10, policy)).toEqual({
      allowed: true,
      retentionCents: 2000,
      refundCents: 8000,
    });

    expect(calculateCancellationRefundCents(10000, 1, policy).allowed).toBe(false);
  });
});

describe('Datas em America/Sao_Paulo', () => {
  it('converte UTC para horário de São Paulo (-03:00)', () => {
    expect(formatTimeSP('2026-12-12T11:00:00.000Z')).toBe('08:00');
  });

  it('formata duração em horas e minutos', () => {
    expect(formatDurationMinutes(270)).toBe('4h 30min');
    expect(formatDurationMinutes(120)).toBe('2h');
  });
});

describe('CPF e validações LGPD', () => {
  it('valida CPFs válidos e rejeita inválidos ou sequências repetidas', () => {
    expect(isValidCpf('52998224725')).toBe(true);
    expect(isValidCpf('11111111111')).toBe(false);
    expect(isValidCpf('12345678900')).toBe(false);
  });

  it('formata e mascara CPF conforme especificação', () => {
    expect(formatCpf('52998224725')).toBe('529.982.247-25');
    expect(maskCpf('52998224725')).toBe('***.982.247-**');
  });
});

describe('Schema de busca', () => {
  it('bloqueia origem igual ao destino', () => {
    const parsed = SearchTripsInputSchema.safeParse({
      originCity: 'Itaperuna',
      destinationCity: 'Itaperuna',
      travelDate: '2026-12-12',
      passengersCount: 1,
    });
    expect(parsed.success).toBe(false);
  });
});
