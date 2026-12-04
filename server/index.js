const { createApp } = require('./app');

const secretKey = process.env.TAP_SECRET_KEY;
if (!secretKey) {
  console.error('TAP_SECRET_KEY is required. Use a Tap TEST secret key (sk_test_...).');
  process.exit(1);
}
const port = Number(process.env.PORT || 8787);
createApp({
  secretKey,
  apiBase: process.env.TAP_API_BASE || undefined,
  publicUrl: process.env.PUBLIC_URL || `http://localhost:${port}`,
}).listen(port, () => console.log(`Malaab payment server on :${port} (${secretKey.startsWith('sk_test_') ? 'test' : 'LIVE'} mode)`));
