import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(__dirname, '..');
dotenv.config({ path: path.join(projectRoot, '.env') });
dotenv.config({ path: path.join(projectRoot, '.env.server'), override: true });

const PORT = Number(process.env.PORT) || 4101;
const app = express();
app.use(cors());
app.use(express.json({ limit: '5mb' }));

const groqApiKey = process.env.GROQ_API_KEY;
if (!groqApiKey) {
  console.error('GROQ_API_KEY not set. Add it to .env.server');
}

const GROQ_MODEL = process.env.GROQ_MODEL || 'llama-3.1-8b-instant';

const callGroq = async ({ systemPrompt, userPrompt, maxTokens = 500 }) => {
  if (!groqApiKey) {
    throw new Error('GROQ API key not configured');
  }

  const resp = await fetch('https://api.groq.com/openai/v1/chat/completions', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${groqApiKey}`,
    },
    body: JSON.stringify({
      model: GROQ_MODEL,
      messages: [
        { role: 'system', content: systemPrompt },
        { role: 'user', content: userPrompt }
      ],
      temperature: 0.3,
      max_tokens: maxTokens
    })
  });

  const body = await resp.json();
  if (!resp.ok) {
    throw new Error(body?.error?.message || `Groq request failed with status ${resp.status}`);
  }

  return body?.choices?.[0]?.message?.content?.trim() || '';
};

const withAiErrorHandling = (handler) => async (req, res) => {
  try {
    const text = await handler(req);
    return res.json({ text: text || 'AI response unavailable right now.' });
  } catch (err) {
    const details = err && err.message ? err.message : String(err);
    console.error('AI proxy error:', details);

    if (details.includes('429') || details.toLowerCase().includes('rate') || details.toLowerCase().includes('quota')) {
      return res.json({
        text: 'I am here with you. The AI service is busy now, please try again shortly.'
      });
    }

    return res.status(500).json({ error: 'AI request failed', details });
  }
};

app.post('/api/ai/chat', withAiErrorHandling(async (req) => {
  const { message, context } = req.body || {};
  if (!message) {
    throw new Error('Missing message');
  }

  const systemPrompt = `You are an AI therapist named Medibot-Sensei. You specialize in ${context || 'general support'}. Be empathetic, practical, and calm. Keep responses under 150 words.`;
  return await callGroq({ systemPrompt, userPrompt: message, maxTokens: 280 });
}));

app.post('/api/ai/analyze', withAiErrorHandling(async (req) => {
  const { parts } = req.body || {};
  const plainText = Array.isArray(parts)
    ? parts
        .map((p) => (typeof p?.text === 'string' ? p.text : ''))
        .filter(Boolean)
        .join('\n')
    : '';

  if (!plainText) {
    throw new Error('Missing analysis parts');
  }

  const systemPrompt = 'You are an expert medical diagnostic assistant. Provide concise and cautious summaries in plain text only.';
  const userPrompt = `Analyze the following patient data and provide a summary under 100 words:\n\n${plainText}`;
  return await callGroq({ systemPrompt, userPrompt, maxTokens: 220 });
}));

app.post('/api/ai/insurance', withAiErrorHandling(async (req) => {
  const { documentContent } = req.body || {};
  if (!documentContent) {
    throw new Error('Missing documentContent');
  }

  const systemPrompt = 'You are an insurance policy analyst. Use plain text, clear sections, and simple language.';
  const userPrompt = `Analyze this insurance content:\n\n${documentContent}\n\nReturn key benefits, exclusions, risks, and actionable advice.`;
  return await callGroq({ systemPrompt, userPrompt, maxTokens: 450 });
}));

app.post('/api/ai/consult', withAiErrorHandling(async (req) => {
  const { prompt } = req.body || {};
  if (!prompt) {
    throw new Error('Missing prompt');
  }

  const systemPrompt = 'You are a professional medical assistant. Be accurate, cautious, and recommend real doctor follow-up when needed.';
  return await callGroq({ systemPrompt, userPrompt: prompt, maxTokens: 320 });
}));

app.listen(PORT, () => {
  console.log(`AI proxy server running on http://localhost:${PORT}`);
});
