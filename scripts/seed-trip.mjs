#!/usr/bin/env node
/**
 * Script CLI `pnpm seed:trip` / `npm run seed:trip`
 * Gera rapidamente uma viagem avulsa de demonstração (is_demo = true) em formato JSON/SQL.
 */
const origin = process.argv[2] ?? 'Itaperuna';
const destination = process.argv[3] ?? 'Rio de Janeiro';
const priceCents = Number(process.argv[4] ?? 8990);
const category = process.argv[5] ?? 'Van Executiva';

const trip = {
  id: crypto.randomUUID(),
  originCity: origin,
  destinationCity: destination,
  departsAt: new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString(),
  categoryLabel: category,
  basePriceCents: priceCents,
  status: 'published',
  isDemo: true,
};

console.log('Viagem demo gerada:');
console.log(JSON.stringify(trip, null, 2));
