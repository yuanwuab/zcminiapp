const express = require('express');
const cors = require('cors');
const path = require('path');
const fs = require('fs');

const dbFile = path.join(__dirname, 'data', 'data.db');
if (!fs.existsSync(dbFile)) {
  console.log('DB not found. Running seed...');
  require('child_process').execSync('node ' + path.join(__dirname, 'data', 'seed.js'), { stdio: 'inherit' });
}

const app = express();
app.use(cors());
app.use(express.json({ limit: '2mb' }));

app.use((req, _res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.url}`);
  next();
});

app.use('/api/v1/auth',       require('./routes/auth'));
app.use('/api/v1/exams',      require('./routes/exam'));
app.use('/api/v1/practice',   require('./routes/practice'));
app.use('/api/v1/membership', require('./routes/membership'));
app.use('/api/v1/users',      require('./routes/user'));
app.use('/api/v1/admin',      require('./routes/admin'));

// Static admin (serve admin/ folder)
app.use('/admin', express.static(path.join(__dirname, '..', 'admin')));

app.get('/', (_req, res) => {
  res.send(`<h2>testapp MVP backend</h2>
<ul>
  <li>API base: <code>/api/v1/</code></li>
  <li>Admin UI: <a href="/admin/">/admin/</a></li>
  <li>Sample: <a href="/api/v1/exams/categories">/api/v1/exams/categories</a></li>
</ul>`);
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`\n  MVP backend:  http://localhost:${PORT}`);
  console.log(`  Admin UI:     http://localhost:${PORT}/admin/`);
  console.log(`  Admin login:  admin / admin123\n`);
});
