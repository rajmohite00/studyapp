const OpenAI = require('openai');

let openaiClient;

const PRIMARY_MODEL = process.env.GROQ_PRIMARY_MODEL || 'openai/gpt-oss-120b';
const FALLBACK_MODEL = process.env.GROQ_FALLBACK_MODEL || 'openai/gpt-oss-20b';
const FAST_MODEL = process.env.GROQ_FAST_MODEL || 'qwen/qwen3.8-27b';

// Auto-discovered active chat models from Groq /models API (for long-term resilience)
let discoveredModelsCache = { models: [], fetchedAt: 0 };
const DISCOVERY_TTL_MS = 6 * 60 * 60 * 1000; // 6 hours

const NON_CHAT_MODEL_RE = /(whisper|orpheus|prompt-guard|safeguard|tts|embed|rerank|guard|vision)/i;

const getOpenAIClient = () => {
  if (!openaiClient) {
    if (!process.env.GROQ_API_KEY) {
      throw new Error('GROQ_API_KEY is not defined');
    }
    openaiClient = new OpenAI({
      apiKey: process.env.GROQ_API_KEY,
      baseURL: 'https://api.groq.com/openai/v1',
      timeout: 45000,
    });
  }
  return openaiClient;
};

/**
 * Dynamically discovers active chat-capable models from Groq's /models endpoint.
 * Ensures AI features keep working even if Groq deprecates or renames older models months/years later.
 */
const discoverActiveChatModels = async (forceRefresh = false) => {
  const now = Date.now();
  if (!forceRefresh && discoveredModelsCache.models.length > 0 && (now - discoveredModelsCache.fetchedAt) < DISCOVERY_TTL_MS) {
    return discoveredModelsCache.models;
  }

  try {
    const openai = getOpenAIClient();
    const list = await openai.models.list();
    const ids = (list?.data || [])
      .filter((m) => m?.id && m.active !== false && !NON_CHAT_MODEL_RE.test(m.id))
      .map((m) => m.id);

    if (ids.length > 0) {
      discoveredModelsCache = { models: ids, fetchedAt: now };
    }
    return ids;
  } catch (err) {
    console.warn('[AI] Model discovery failed:', err.message);
    return discoveredModelsCache.models;
  }
};

const isModelUnavailableError = (err) => {
  const msg = (err?.message || '').toLowerCase();
  const code = (err?.code || '').toLowerCase();
  return err?.status === 404 ||
    code === 'model_not_found' ||
    code === 'model_decommissioned' ||
    msg.includes('does not exist') ||
    msg.includes('decommissioned');
};

/**
 * Robust JSON parser for LLM responses.
 * Handles plain JSON, markdown ```json blocks, and JSON embedded in prose.
 */
const safeParseJson = (raw) => {
  if (!raw) throw new Error('Empty AI response');
  const text = raw.trim();

  const fenceMatch = text.match(/```(?:json)?\s*([\s\S]+?)\s*```/);
  if (fenceMatch) {
    try { return JSON.parse(fenceMatch[1].trim()); } catch (_) {}
  }

  try { return JSON.parse(text); } catch (_) {}

  const first = text.indexOf('{');
  const last = text.lastIndexOf('}');
  if (first !== -1 && last > first) {
    try { return JSON.parse(text.slice(first, last + 1)); } catch (_) {}
  }

  const arrFirst = text.indexOf('[');
  const arrLast = text.lastIndexOf(']');
  if (arrFirst !== -1 && arrLast > arrFirst) {
    try { return JSON.parse(text.slice(arrFirst, arrLast + 1)); } catch (_) {}
  }

  throw new Error(`Could not parse AI response as JSON. Raw (first 200): ${text.slice(0, 200)}`);
};

/**
 * Execute a chat completion with automatic fallback across preferred Groq models,
 * plus live model discovery if configured models are ever deprecated/retired.
 */
const createCompletionWithFallback = async ({
  messages,
  maxTokens = 1500,
  temperature = 0.7,
  jsonMode = false,
  models = [PRIMARY_MODEL, FALLBACK_MODEL, FAST_MODEL],
}) => {
  const openai = getOpenAIClient();
  const tried = new Set();
  let lastErr;
  let sawMissingModel = false;

  const tryModel = async (model) => {
    if (tried.has(model)) return null;
    tried.add(model);

    const effectiveMaxTokens = model.startsWith('openai/gpt-oss')
      ? Math.max(maxTokens, 1200)
      : maxTokens;

    try {
      const res = await openai.chat.completions.create({
        model,
        messages,
        max_tokens: effectiveMaxTokens,
        temperature,
        ...(jsonMode ? { response_format: { type: 'json_object' } } : {}),
      });

      const content = res?.choices?.[0]?.message?.content;
      if (content && content.trim().length > 0) {
        return res;
      }
      throw new Error(`Empty response from ${model}`);
    } catch (err) {
      lastErr = err;
      if (isModelUnavailableError(err)) sawMissingModel = true;
      console.error(`[AI] Model ${model} failed:`, err.message);
      return null;
    }
  };

  for (const model of models) {
    const res = await tryModel(model);
    if (res) return res;
  }

  // Self-heal: query live Groq /models list if preferred models are deprecated or all failed
  if (sawMissingModel || lastErr) {
    const discovered = await discoverActiveChatModels(true);
    for (const model of discovered) {
      const res = await tryModel(model);
      if (res) return res;
    }
  }

  throw lastErr;
};

module.exports = {
  getOpenAIClient,
  createCompletionWithFallback,
  discoverActiveChatModels,
  safeParseJson,
  PRIMARY_MODEL,
  FALLBACK_MODEL,
  FAST_MODEL,
};
