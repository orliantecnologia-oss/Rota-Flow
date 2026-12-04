#!/usr/bin/env node
/**
 * Gerador de imagens RotaFlow via Nano Banana (Gemini API direta ou OpenRouter).
 * Uso com Gemini API (preferencial):
 *   $env:GEMINI_API_KEY="AQ...." ; npm.cmd run images:banana
 * Uso com OpenRouter:
 *   $env:OPENROUTER_API_KEY="sk-or-..." ; npm.cmd run images:banana
 */
import fs from 'node:fs';
import path from 'node:path';

const geminiKey = process.env.GEMINI_API_KEY;
const openRouterKey = process.env.OPENROUTER_API_KEY;

if (!geminiKey && !openRouterKey) {
  console.error('Defina GEMINI_API_KEY ou OPENROUTER_API_KEY antes de executar.');
  process.exit(1);
}

const outDir = path.resolve(process.cwd(), 'apps/passenger/public/assets/banana');
fs.mkdirSync(outDir, { recursive: true });

const assets = [
  {
    filename: 'banana-bus-hero.png',
    prompt:
      'Photorealistic modern luxury highway coach bus painted in deep navy blue (#10243A) with sleek vibrant orange (#F28C38) side stripe, driving on a scenic Brazilian coastal highway at golden hour with mountains and Rio skyline in the far distance. Clean commercial mobility photography, no text overlays.',
  },
  {
    filename: 'banana-van.png',
    prompt:
      'Photorealistic modern Mercedes-Benz Sprinter executive passenger van in deep navy blue (#10243A) with subtle vibrant orange (#F28C38) trim, studio three-quarter front angle on a clean soft off-white (#F5F7FA) background, crisp studio lighting, no text.',
  },
  {
    filename: 'banana-micro.png',
    prompt:
      'Photorealistic modern executive micro-bus in deep navy blue (#173D59) with vibrant orange (#F28C38) accent stripe, studio three-quarter front angle on a clean soft off-white (#F5F7FA) background, crisp lighting, no text.',
  },
  {
    filename: 'banana-dest-rio.png',
    prompt:
      'Scenic golden-hour travel photography of Rio de Janeiro showing Christ the Redeemer and Guanabara Bay with warm sunlight, vibrant natural colors, crisp travel card photo, no text.',
  },
  {
    filename: 'banana-dest-cabofrio.png',
    prompt:
      'Scenic aerial travel photography of Cabo Frio Brazil with crystal-clear turquoise ocean water, white sand beach, and sunny blue sky, vibrant travel destination photo, no text.',
  },
  {
    filename: 'banana-dest-sp.png',
    prompt:
      'Scenic sunset travel photography of Ponte Estaiada Octavio Frias de Oliveira bridge in Sao Paulo Brazil with warm city lights and modern skyline, crisp travel photo, no text.',
  },
  {
    filename: 'banana-dest-campos.png',
    prompt:
      'Scenic golden-hour travel photography of a historic Brazilian city square with colonial church architecture and palm trees in Campos dos Goytacazes, warm sunlight, no text.',
  },
  {
    filename: 'banana-onboarding-seats.png',
    prompt:
      'Clean modern 3D isometric illustration of a luxury coach bus interior aisle with rows of seats: most seats in soft sky blue, one highlighted seat in vibrant orange (#F28C38) with a white checkmark, occupied seats in neutral light gray. Crisp SaaS mobility illustration on pure white background, no text.',
  },
  {
    filename: 'banana-onboarding-ticket.png',
    prompt:
      'Clean 3D editorial illustration of a hand holding a sleek modern smartphone displaying a digital bus boarding pass with a crisp black-and-white QR code and navy/orange accent header, soft studio lighting on clean light background, no gibberish text.',
  },
];

async function generateViaGemini(prompt) {
  const models = ['gemini-3.1-flash-lite-image', 'gemini-2.5-flash-image'];
  let lastErr;
  for (const model of models) {
    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${encodeURIComponent(
        geminiKey,
      )}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          contents: [{ parts: [{ text: prompt }] }],
          generationConfig: {
            responseModalities: ['IMAGE', 'TEXT'],
          },
        }),
      },
    );

    if (!res.ok) {
      lastErr = new Error(`${model}: ${res.status} ${await res.text()}`);
      continue;
    }

    const data = await res.json();
    const parts = data?.candidates?.[0]?.content?.parts ?? [];
    const imgPart = parts.find((p) => p.inlineData?.data);
    if (imgPart?.inlineData?.data) {
      return Buffer.from(imgPart.inlineData.data, 'base64');
    }
    lastErr = new Error(`${model}: resposta sem inlineData de imagem`);
  }
  throw lastErr;
}

async function generateViaOpenRouter(prompt) {
  const res = await fetch('https://openrouter.ai/api/v1/chat/completions', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${openRouterKey}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      model: 'google/gemini-3.1-flash-lite-image',
      messages: [{ role: 'user', content: prompt }],
      modalities: ['image', 'text'],
    }),
  });
  if (!res.ok) throw new Error(`${res.status} ${await res.text()}`);
  const data = await res.json();
  const imageUrl = data?.choices?.[0]?.message?.images?.[0]?.image_url?.url;
  if (!imageUrl || !imageUrl.startsWith('data:image/')) {
    throw new Error('Resposta sem data URL de imagem');
  }
  return Buffer.from(imageUrl.split(',')[1], 'base64');
}

let successCount = 0;
for (const item of assets) {
  process.stdout.write(`Gerando ${item.filename}... `);
  try {
    const buf = geminiKey
      ? await generateViaGemini(item.prompt)
      : await generateViaOpenRouter(item.prompt);
    fs.writeFileSync(path.join(outDir, item.filename), buf);
    successCount++;
    console.log(`OK (${Math.round(buf.length / 1024)} KB)`);
  } catch (err) {
    console.log(`FALHOU: ${err instanceof Error ? err.message : String(err)}`);
  }
}

console.log(`Concluído: ${successCount}/${assets.length} imagens geradas em ${outDir}`);
