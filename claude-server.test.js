const test = require('node:test');
const assert = require('node:assert');
const server = require('./server');
const { version } = require('./package.json');

test('ana sayfa environment ve versiyonu gösterir', async (t) => {
  await new Promise((resolve) => server.listen(0, resolve));
  t.after(() => server.close());

  const res = await fetch(`http://127.0.0.1:${server.address().port}/`);
  const html = await res.text();

  assert.strictEqual(res.status, 200);
  assert.match(html, /Environment: <strong>lokal<\/strong>/);
  assert.ok(html.includes(`Versiyon: <strong>${version}</strong>`));
});
