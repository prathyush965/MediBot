const getAiProxyUrl = () => {
  const configuredProxy = (import.meta as any).env?.VITE_AI_PROXY_URL?.trim();
  if (configuredProxy) {
    return configuredProxy;
  }

  const backendBaseUrl = (import.meta as any).env?.VITE_BACKEND_URL?.trim();
  if (backendBaseUrl) {
    return `${backendBaseUrl.replace(/\/+$/, "")}/api/ai/chat`;
  }

  // Use local backend during localhost development.
  if (typeof window !== "undefined" && window.location?.origin) {
    const { hostname, origin } = window.location;
    if (hostname === "localhost" || hostname === "127.0.0.1") {
      return "http://localhost:4101/api/ai/chat";
    }

    // Use same-origin in production deployments.
    return `${origin}/api/ai/chat`;
  }

  return "http://localhost:4101/api/ai/chat";
};

const postAi = async (endpoint: string, payload: Record<string, any>, fallback: string) => {
  try {
    const baseChatUrl = getAiProxyUrl();
    const baseUrl = baseChatUrl.replace(/\/chat$/, '');
    const resp = await fetch(`${baseUrl}/${endpoint}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });

    if (!resp.ok) {
      const body = await resp.text();
      console.error(`AI ${endpoint} error`, resp.status, body);
      return fallback;
    }

    const data = await resp.json();
    return data?.text || fallback;
  } catch (error) {
    console.error(`AI ${endpoint} request failed:`, error);
    return fallback;
  }
};

export const analyzeMedicalRecords = async (parts: any[]) => {
  return postAi('analyze', { parts }, "Unable to perform AI analysis at this time.");
};

export const insuranceInterpreter = async (documentContent: string) => {
  return postAi('insurance', { documentContent }, "Unable to generate insurance analysis at this time.");
};

export const therapistChat = async (message: string, context: string) => {
  try {
    const cleanMessage = message.trim();
    if (!cleanMessage) {
      return "Please tell me what is on your mind so I can help.";
    }

    // Call local AI proxy to keep API key server-side
    const proxyUrl = getAiProxyUrl();
    const resp = await fetch(proxyUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ message: cleanMessage, context })
    });
    if (!resp.ok) {
      const body = await resp.text();
      console.error('AI proxy error', resp.status, body);
      return "I'm here for you, but I'm having trouble connecting right now. Take a deep breath.";
    }
    const data = await resp.json();
    return data?.text || "I'm here for you, but I'm having trouble connecting right now. Take a deep breath.";
  } catch (error) {
    console.error('Therapist proxy error:', error);
    return "I'm here for you, but I'm having trouble connecting right now. Take a deep breath.";
  }
};

export const medicalConsultant = async (prompt: string) => {
  return postAi('consult', { prompt }, "Consultation unavailable.");
};