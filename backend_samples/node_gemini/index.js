import cors from 'cors';
import dotenv from 'dotenv';
import express from 'express';
import { GoogleGenAI } from '@google/genai';

dotenv.config();

const app = express();
const port = Number(process.env.PORT ?? 8080);
const model = process.env.GEMINI_MODEL ?? 'gemini-2.5-flash';
const apiKey = process.env.GEMINI_API_KEY;

app.use(cors());
app.use(express.json({ limit: '1mb' }));

const ai = apiKey ? new GoogleGenAI({ apiKey }) : null;

if (!apiKey) {
  console.warn(
    '[WARN] GEMINI_API_KEY is missing. Falling back to deterministic heuristic output.',
  );
}

app.get('/health', (_, res) => {
  res.json({ ok: true, model, hasGeminiKey: Boolean(apiKey) });
});

app.post('/analyze-stock', async (req, res) => {
  const validation = validateRequest(req.body);
  if (!validation.ok) {
    return res.status(400).json({ error: validation.error });
  }

  const payload = validation.value;

  try {
    const insight = ai
      ? await generateGeminiInsight(payload)
      : buildHeuristicInsight(payload);
    return res.json(insight);
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Unknown error';
    return res.status(500).json({ error: `Gemini analysis failed: ${message}` });
  }
});

app.listen(port, () => {
  console.log(`Gemini stock analyzer backend listening on :${port}`);
});

function validateRequest(body) {
  if (!body || typeof body !== 'object') {
    return { ok: false, error: 'Request body must be a JSON object.' };
  }

  const value = {
    scannedCode: toStringValue(body.scannedCode),
    stockId: toStringValue(body.stockId),
    stockName: toStringValue(body.stockName),
    sku: toStringValue(body.sku),
    unitPrice: toNumber(body.unitPrice),
    quantityInStock: toInt(body.quantityInStock),
    soldTodayUnits: toInt(body.soldTodayUnits),
    todayRevenue: toNumber(body.todayRevenue),
    pendingSalesCount: toInt(body.pendingSalesCount),
    totalCatalogItems: toInt(body.totalCatalogItems),
    totalUnitsInStore: toInt(body.totalUnitsInStore),
  };

  if (!value.stockId || !value.stockName || !value.sku) {
    return { ok: false, error: 'stockId, stockName, and sku are required.' };
  }

  if (value.quantityInStock < 0 || value.soldTodayUnits < 0) {
    return {
      ok: false,
      error: 'quantityInStock and soldTodayUnits must be zero or positive.',
    };
  }

  return { ok: true, value };
}

async function generateGeminiInsight(payload) {
  const prompt = [
    'You are a retail POS stock-risk analyst.',
    'Return JSON only with this schema:',
    '{"summary":string,"riskLevel":"low|medium|high","recommendedAction":string,"suggestedReorderQty":number,"confidence":number,"signals":string[],"model":string}',
    'Rules:',
    '- confidence must be between 0 and 1',
    '- suggestedReorderQty must be >= 0',
    '- keep summary under 35 words',
    '- do not include markdown or extra keys',
    '',
    `Input: ${JSON.stringify(payload)}`,
  ].join('\n');

  const response = await ai.models.generateContent({
    model,
    contents: prompt,
    config: {
      responseMimeType: 'application/json',
      temperature: 0.2,
    },
  });

  const raw = typeof response.text === 'function'
    ? await response.text()
    : response.text;

  const parsed = JSON.parse(raw);
  return normalizeInsight(parsed);
}

function buildHeuristicInsight(payload) {
  const qty = payload.quantityInStock;
  const sold = payload.soldTodayUnits;
  const velocitySafe = Math.max(sold, 1);
  const daysCover = qty / velocitySafe;

  let riskLevel = 'low';
  if (qty <= 6 || daysCover < 2) {
    riskLevel = 'high';
  } else if (qty <= 14 || daysCover < 4) {
    riskLevel = 'medium';
  }

  const targetCoverDays = 5;
  const suggestedReorderQty = Math.max(
    0,
    Math.ceil(targetCoverDays * velocitySafe - qty),
  );

  const signals = [
    `In-stock: ${qty} units`,
    `Sold today: ${sold} units`,
    `Estimated cover: ${daysCover.toFixed(1)} days`,
  ];

  const recommendedAction =
    riskLevel === 'high'
      ? 'Reorder immediately and monitor next 24 hours sales.'
      : riskLevel === 'medium'
        ? 'Prepare replenishment in the next cycle.'
        : 'No urgent reorder needed; keep normal monitoring.';

  return normalizeInsight({
    summary: `${payload.stockName} (${payload.sku}) shows ${riskLevel} stock risk with current sales pace.`,
    riskLevel,
    recommendedAction,
    suggestedReorderQty,
    confidence: 0.66,
    signals,
    model: `${model} (heuristic-fallback)`,
  });
}

function normalizeInsight(raw) {
  const risk = normalizeRiskLevel(toStringValue(raw?.riskLevel));

  return {
    summary: toStringValue(raw?.summary) || 'No summary generated.',
    riskLevel: risk,
    recommendedAction:
      toStringValue(raw?.recommendedAction) ||
      'Review sales trend and stock availability.',
    suggestedReorderQty: Math.max(0, toInt(raw?.suggestedReorderQty)),
    confidence: clamp(toNumber(raw?.confidence), 0, 1),
    signals: Array.isArray(raw?.signals)
      ? raw.signals.map((item) => String(item))
      : [],
    model: toStringValue(raw?.model) || model,
  };
}

function normalizeRiskLevel(value) {
  const normalized = String(value || '').toLowerCase();
  if (normalized === 'high' || normalized === 'medium' || normalized === 'low') {
    return normalized;
  }
  return 'low';
}

function toStringValue(value) {
  return value == null ? '' : String(value).trim();
}

function toNumber(value) {
  const n = Number(value);
  return Number.isFinite(n) ? n : 0;
}

function toInt(value) {
  const n = Number(value);
  return Number.isFinite(n) ? Math.round(n) : 0;
}

function clamp(value, min, max) {
  return Math.min(max, Math.max(min, value));
}
