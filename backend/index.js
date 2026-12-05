require('dotenv').config();
const express = require('express');
const cors = require('cors');

const catalogRoutes = require('./src/routes/catalog');
const searchRoutes = require('./src/routes/search');
const discoverRoutes = require('./src/routes/discover');
const metaRoutes = require('./src/routes/meta');
const tvRoutes = require('./src/routes/tv');
const streamsRoutes = require('./src/routes/streams');
const { proxyPlutoHls } = require('./src/services/pluto');

const app = express();
app.use(cors());
app.use(express.json());

app.get('/health', (req, res) => {
  res.json({ status: 'ok', app: 'MeuApp Backend' });
});

app.use('/api', searchRoutes);
app.use('/api', discoverRoutes);
app.use('/api', catalogRoutes);
app.use('/api/meta', metaRoutes);
app.use('/api/tv', tvRoutes);
app.use('/api/streams', streamsRoutes);

app.use('/pluto', async (req, res) => {
  const caminhoLimpo = req.path.replace(/^\//, '');
  const resultado = await proxyPlutoHls(caminhoLimpo, req.protocol, req.get('host'));
  if (resultado.status === 200) {
    res.setHeader('Content-Type', 'application/vnd.apple.mpegurl');
    res.setHeader('Access-Control-Allow-Origin', '*');
  }
  res.status(resultado.status).send(resultado.body);
});

const PORT = process.env.PORT || 3000;
if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Servidor MeuApp rodando em http://localhost:${PORT}`);
  });
}

module.exports = app;
