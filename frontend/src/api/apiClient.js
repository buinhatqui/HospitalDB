const API_BASE_URL = '/api';

function extractBackendMessage(payload, fallback) {
  const message = payload?.message || fallback;
  if (!message || !message.includes('default message [')) return message;

  const matches = [...message.matchAll(/default message \[(.*?)]/g)];
  if (matches.length === 0) return message;

  return [...new Set(matches.map((match) => match[1]))].join(', ');
}

async function request(path, options = {}) {
  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers: {
      'Content-Type': 'application/json',
      ...(options.headers || {}),
    },
  });

  let payload = null;
  const text = await response.text();

  if (text) {
    try {
      payload = JSON.parse(text);
    } catch {
      throw new Error(text);
    }
  }

  if (!response.ok) {
    throw new Error(extractBackendMessage(payload, `HTTP ${response.status}`));
  }

  if (payload && typeof payload.code !== 'undefined' && payload.code !== 1000) {
    throw new Error(extractBackendMessage(payload, 'Backend trả về lỗi'));
  }

  return payload;
}

export const apiClient = {
  get(path) {
    return request(path);
  },
  post(path, body) {
    return request(path, {
      method: 'POST',
      body: JSON.stringify(body),
    });
  },
  put(path, body) {
    return request(path, {
      method: 'PUT',
      body: JSON.stringify(body),
    });
  },
  delete(path) {
    return request(path, { method: 'DELETE' });
  },
};
