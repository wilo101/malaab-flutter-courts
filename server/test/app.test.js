const test = require('node:test');
const assert = require('node:assert');
const { createApp } = require('../app');

function start(fetchImpl) {
  const server = createApp({ secretKey: 'sk_test_x', fetchImpl, publicUrl: 'https://pay.example' });
  return new Promise((resolve) => server.listen(0, () => resolve({ server, base: `http://127.0.0.1:${server.address().port}` })));
}
const post = (base, body) => fetch(base + '/charges', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body) });
const okCharge = (status = 'INITIATED') => ({ id: 'chg_TS1', status, amount: 120, currency: 'EGP', transaction: { url: 'https://tap.example/pay' }, response: { message: 'ok' } });

test('health reports test mode', async () => {
  const { server, base } = await start(async () => ({ status: 200, json: async () => ({}) }));
  const j = await (await fetch(base + '/health')).json();
  assert.deepStrictEqual(j, { ok: true, mode: 'test' });
  server.close();
});

test('creates an EGP charge and returns the hosted page url', async () => {
  const calls = [];
  const { server, base } = await start(async (url, opts) => { calls.push({ url, opts }); return { status: 200, json: async () => okCharge() }; });
  const r = await post(base, { amountMinor: 12000, idempotencyKey: 'bk_1234', customerName: 'Ali' });
  const j = await r.json();
  assert.strictEqual(r.status, 200);
  assert.strictEqual(j.id, 'chg_TS1');
  assert.strictEqual(j.url, 'https://tap.example/pay');
  assert.strictEqual(j.amountMinor, 12000);
  const sent = JSON.parse(calls[0].opts.body);
  assert.strictEqual(sent.amount, 120);
  assert.strictEqual(sent.currency, 'EGP');
  assert.strictEqual(sent.redirect.url, 'https://pay.example/return');
  assert.strictEqual(calls[0].opts.headers.Authorization, 'Bearer sk_test_x');
  server.close();
});

test('rejects bad amounts, currencies and keys before calling Tap', async () => {
  let called = 0;
  const { server, base } = await start(async () => { called++; return { status: 200, json: async () => okCharge() }; });
  assert.strictEqual((await post(base, { amountMinor: 5, idempotencyKey: 'bk_1234' })).status, 400);
  assert.strictEqual((await post(base, { amountMinor: 12000.5, idempotencyKey: 'bk_1234' })).status, 400);
  assert.strictEqual((await post(base, { amountMinor: 9999999, idempotencyKey: 'bk_1234' })).status, 400);
  assert.strictEqual((await post(base, { amountMinor: 12000, currency: 'USD', idempotencyKey: 'bk_1234' })).status, 400);
  assert.strictEqual((await post(base, { amountMinor: 12000, idempotencyKey: 'x' })).status, 400);
  assert.strictEqual(called, 0);
  server.close();
});

test('the same idempotency key reuses a live charge', async () => {
  const calls = [];
  const { server, base } = await start(async (url, opts) => { calls.push(opts.method); return { status: 200, json: async () => okCharge() }; });
  const a = await (await post(base, { amountMinor: 12000, idempotencyKey: 'bk_same' })).json();
  const b = await (await post(base, { amountMinor: 12000, idempotencyKey: 'bk_same' })).json();
  assert.strictEqual(a.id, b.id);
  assert.deepStrictEqual(calls, ['POST', 'GET']);
  server.close();
});

test('reads a charge and maps provider errors', async () => {
  const { server, base } = await start(async (url) => url.endsWith('/charges/chg_OK1')
    ? { status: 200, json: async () => okCharge('CAPTURED') }
    : { status: 404, json: async () => ({}) });
  assert.strictEqual((await (await fetch(base + '/charges/chg_OK1')).json()).status, 'CAPTURED');
  assert.strictEqual((await fetch(base + '/charges/chg_MISSING')).status, 404);
  assert.strictEqual((await fetch(base + '/nope')).status, 404);
  server.close();
});

test('a provider rejection becomes a 502 with its message', async () => {
  const { server, base } = await start(async () => ({ status: 400, json: async () => ({ errors: [{ description: 'Invalid amount' }] }) }));
  const r = await post(base, { amountMinor: 12000, idempotencyKey: 'bk_err1' });
  assert.strictEqual(r.status, 502);
  assert.strictEqual((await r.json()).error, 'Invalid amount');
  server.close();
});
