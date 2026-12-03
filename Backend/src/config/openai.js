const OpenAI = require('openai');

let openaiClient;

const PRIMARY_MODEL = process.env.GROQ_PRIMARY_MODEL || 'openai/gpt-oss-120b';
const FALLBACK_MODEL = process.env.GROQ_FALLBACK_MODEL || 'openai/gpt-oss-20b';
const FAST_MODEL = process.env.GROQ_FAST_MODEL || 'qwen/qwen3.8-27b';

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
 * Execute a chat completion with automatic fallback across active Groq models.
 * Ensures adequate max_tokens for reasoning models so content is never truncated empty.
 */
const createCompletionWithFallback = async ({
  messages,
  maxTokens = 1500,
  temperature = 0.7,
  jsonMode = false,
  models = [PRIMARY_MODEL, FALLBACK_MODEL, FAST_MODEL],
}) => {
  const openai = getOpenAIClient();
  let lastErr;

  for (const model of models) {
    try {
      const effectiveMaxTokens = model.startsWith('openai/gpt-oss')
        ? Math.max(maxTokens, 1200)
        : maxTokens;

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
      console.error(`[AI] Model ${model} failed:`, err.message);
    }
  }

  throw lastErr;
};

module.exports = {
  getOpenAIClient,
  createCompletionWithFallback,
  PRIMARY_MODEL,
  FALLBACK_MODEL,
  FAST_MODEL,
};
