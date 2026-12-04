// Small payment server for Malaab. It holds the Tap secret key so the app never does.
// Env: TAP_SECRET_KEY (required), PORT (default 8787), TAP_API_BASE (default https://api.tap.company/v2),
// PUBLIC_URL (used for the return page).
const http = require('http');

const MIN_MINOR = 1000; // 10 EGP
const MAX_MINOR = 500000; // 5,000 EGP
const CURRENCIES = ['EGP'];
const DEAD = ['FAILED', 'DECLINED', 'CANCELLED', 'ABANDONED', 'TIMEDOUT', 'RESTRICTED', 'VOID'];

function createApp({ secretKey, fetchImpl = fetch, apiBase = 'https://api.tap.company/v2', publicUrl = 'http://localhost:8787' }) {
  const byKey = new Map(); // idempotency key -> charge id
  const tap = async (method, path, body) => {
    const res = await fetchImpl(apiBase + path, {
      method,
      headers: { Authorization: 'Bearer ' + secretKey, 'Content-Type': 'application/json' },
      body: body ? JSON.stringify(body) : undefined,
    });
    let json = {};
    try { json = await res.json(); } catch (e) { /* non-JSON error body */ }
    return { status: res.status, json };
  };
  const send = (res, code, obj, type = 'application/json') => {
    res.writeHead(code, {
      'Content-Type': type,
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Headers': 'Content-Type',
      'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
    });
    res.end(type === 'application/json' ? JSON.stringify(obj) : obj);
  };
  const readBody = (req) => new Promise((resolve, reject) => {
    let d = '';
    req.on('data', (c) => { d += c; if (d.length > 10000) { reject(new Error('too large')); req.destroy(); } });
    req.on('end', () => { try { resolve(d ? JSON.parse(d) : {}); } catch (e) { reject(new Error('bad json')); } });
  });
  const view = (c) => ({
    id: c.id,
    status: c.status,
    amountMinor: Math.round(Number(c.amount) * 100),
    currency: c.currency,
    url: c.transaction && c.transaction.url,
    message: c.response && c.response.message,
  });

  return http.createServer(async (req, res) => {
    try {
      const url = new URL(req.url, 'http://x');
      if (req.method === 'OPTIONS') return send(res, 204, '', 'text/plain');
      if (req.method === 'GET' && url.pathname === '/health') {
        return send(res, 200, { ok: true, mode: secretKey.startsWith('sk_test_') ? 'test' : 'live' });
      }
      if (req.method === 'GET' && url.pathname === '/return') {
        return send(res, 200, '<!doctype html><meta charset="utf-8"><meta name=viewport content="width=device-width"><body style="font-family:sans-serif;text-align:center;padding:48px"><h2>Thanks / شكرًا</h2><p>You can go back to Malaab. The app is checking your payment.</p><p>ارجع إلى تطبيق ملعب. التطبيق بيتحقق من الدفع.</p>', 'text/html; charset=utf-8');
      }
      if (req.method === 'POST' && url.pathname === '/charges') {
        let b;
        try { b = await readBody(req); } catch (e) { return send(res, 400, { error: 'Invalid request body' }); }
        const amountMinor = b.amountMinor;
        const currency = b.currency || 'EGP';
        const key = String(b.idempotencyKey || '');
        if (!Number.isInteger(amountMinor) || amountMinor < MIN_MINOR || amountMinor > MAX_MINOR) {
          return send(res, 400, { error: 'amountMinor must be a whole number between 1000 and 500000' });
        }
        if (!CURRENCIES.includes(currency)) return send(res, 400, { error: 'Unsupported currency' });
        if (!/^[A-Za-z0-9_-]{4,64}$/.test(key)) {
          return send(res, 400, { error: 'idempotencyKey is required (4 to 64 letters, digits, - or _)' });
        }
        if (byKey.has(key)) {
          const prev = await tap('GET', '/charges/' + byKey.get(key));
          if (prev.status === 200 && !DEAD.includes(prev.json.status)) return send(res, 200, view(prev.json));
        }
        const r = await tap('POST', '/charges', {
          amount: amountMinor / 100,
          currency,
          customer_initiated: true,
          threeDSecure: true,
          save_card: false,
          description: 'Malaab court deposit',
          reference: { transaction: key, order: key },
          receipt: { email: false, sms: false },
          customer: { first_name: String(b.customerName || 'Customer').slice(0, 40), email: b.customerEmail || 'customer@example.com' },
          source: { id: 'src_all' },
          redirect: { url: publicUrl + '/return' },
        });
        if (r.status !== 200 || !r.json.id) {
          return send(res, 502, { error: (r.json.errors && r.json.errors[0] && r.json.errors[0].description) || 'The payment provider rejected the request' });
        }
        byKey.set(key, r.json.id);
        return send(res, 200, view(r.json));
      }
      const m = req.method === 'GET' && url.pathname.match(/^\/charges\/(chg_[A-Za-z0-9]+)$/);
      if (m) {
        const r = await tap('GET', '/charges/' + m[1]);
        if (r.status !== 200) return send(res, r.status === 404 ? 404 : 502, { error: 'Could not read the charge' });
        return send(res, 200, view(r.json));
      }
      send(res, 404, { error: 'Not found' });
    } catch (e) {
      send(res, 500, { error: 'Server error' });
    }
  });
}
module.exports = { createApp };
