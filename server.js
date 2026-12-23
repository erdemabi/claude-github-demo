const http = require('node:http');
const { version } = require('./package.json');

const PORT = process.env.PORT || 3000;
const APP_ENV = process.env.APP_ENV || 'local';
const BASLIK = 'Claude GitHub Demo Uygulaması';

const escapeHtml = (s) => String(s).replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);

function sayfa() {
  return `<!doctype html>
<html lang="tr">
<head>
  <meta charset="utf-8">
  <title>${BASLIK}</title>
  <style>body { font: 32px system-ui, sans-serif; text-align: center; margin-top: 20vh; }</style>
</head>
<body>
  <h1>${BASLIK}</h1>
  <p>Environment: <strong>${escapeHtml(APP_ENV)}</strong></p>
  <p>Versiyon: <strong>${escapeHtml(version)}</strong></p>
  <p><a href="mailto:iletisim@example.com">Bize ulaşın</a></p>
</body>
</html>`;
}

const server = http.createServer((req, res) => {
  if (req.url !== '/') {
    res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
    return res.end('Bulunamadı');
  }
  res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
  res.end(sayfa());
});

if (require.main === module) {
  server.listen(PORT, () => console.log(`${APP_ENV} v${version} port ${PORT}`));
}

module.exports = server;
