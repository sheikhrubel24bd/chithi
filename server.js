const express = require('express'), http = require('http'), crypto = require('crypto');
const fs = require('fs'), path = require('path'), { WebSocketServer } = require('ws');
const DATA_DIR = path.join(__dirname, 'data');
const FILE = path.join(DATA_DIR, 'db.json');
const TEMP_FILE = FILE + '.tmp';

// Ensure the storage directory exists on fresh deployments.
fs.mkdirSync(DATA_DIR, { recursive: true });

let db = { users: {}, tokens: {}, messages: [] };
if (fs.existsSync(FILE)) {
  // Do not silently reset user data if the database file is damaged.
  db = JSON.parse(fs.readFileSync(FILE, 'utf8'));
  if (!db || typeof db !== 'object' || !db.users || !db.tokens || !Array.isArray(db.messages)) {
    throw new Error('data/db.json-এর গঠন সঠিক নয়; ব্যাকআপ যাচাই করুন।');
  }
}

let timer;
const save = () => {
  clearTimeout(timer);
  timer = setTimeout(() => {
    try {
      // Write to a temporary file first, then atomically replace the database.
      fs.writeFileSync(TEMP_FILE, JSON.stringify(db), 'utf8');
      fs.renameSync(TEMP_FILE, FILE);
    } catch (error) {
      console.error('ডেটা সংরক্ষণ করা যায়নি:', error);
    }
  }, 200);
};
const hash = (p, s) => crypto.scryptSync(p, s, 32).toString('hex');
const app = express(); app.use(express.json()); app.use(express.static(path.join(__dirname, 'public')));
const auth = (req, res, next) => {
  const u = db.tokens[(req.headers.authorization || '').slice(7)];
  if (!u) return res.status(401).json({ error: 'আবার লগইন করুন' });
  req.user = u; next();
};
const session = (res, u) => { const t = crypto.randomBytes(24).toString('hex'); db.tokens[t] = u; save(); res.json({ token: t, username: u }); };
app.post('/api/register', (req, res) => {
  const { username: u, password: p } = req.body || {};
  if (!/^[a-z0-9_]{3,20}$/.test(u || '')) return res.status(400).json({ error: 'ইউজারনেম ৩–২০ অক্ষরের, শুধু a-z, 0-9 ও _ ব্যবহার করুন' });
  if (!p || p.length < 6) return res.status(400).json({ error: 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের দিন' });
  if (db.users[u]) return res.status(409).json({ error: 'এই ইউজারনেম আগে থেকেই আছে' });
  const salt = crypto.randomBytes(16).toString('hex'); db.users[u] = { salt, hash: hash(p, salt) }; session(res, u);
});
app.post('/api/login', (req, res) => {
  const { username: u, password: p } = req.body || {}; const r = db.users[u];
  if (!r || hash(p || '', r.salt) !== r.hash) return res.status(401).json({ error: 'ইউজারনেম বা পাসওয়ার্ড মেলেনি' });
  session(res, u);
});
app.get('/api/users', auth, (req, res) => {
  const q = String(req.query.q || '').toLowerCase();
  res.json(Object.keys(db.users).filter(u => u !== req.user && q && u.includes(q)).slice(0, 20));
});
app.get('/api/chats', auth, (req, res) => {
  const seen = {};
  for (let i = db.messages.length - 1; i >= 0; i--) {
    const m = db.messages[i]; if (m.from !== req.user && m.to !== req.user) continue;
    const peer = m.from === req.user ? m.to : m.from; if (!seen[peer]) seen[peer] = { peer, last: m.text, at: m.at };
  }
  res.json(Object.values(seen));
});
app.get('/api/messages/:peer', auth, (req, res) => {
  const p = req.params.peer;
  res.json(db.messages.filter(m => (m.from === req.user && m.to === p) || (m.from === p && m.to === req.user)).slice(-500));
});
const server = http.createServer(app), wss = new WebSocketServer({ server }), online = {};
wss.on('connection', (ws, req) => {
  const u = db.tokens[new URL(req.url, 'http://x').searchParams.get('token')];
  if (!u) return ws.close();
  (online[u] ||= new Set()).add(ws);
  ws.on('close', () => online[u].delete(ws));
  ws.on('message', raw => {
    let d; try { d = JSON.parse(raw); } catch { return; }
    const text = String(d.text || '').trim().slice(0, 4000);
    if (!text || !db.users[d.to]) return;
    const m = { id: crypto.randomUUID(), from: u, to: d.to, text, at: Date.now() };
    db.messages.push(m); save();
    for (const x of [u, d.to]) (online[x] || []).forEach(s => s.send(JSON.stringify(m)));
  });
});
server.listen(process.env.PORT || 3000, () => console.log('চিঠি চালু: http://localhost:' + (process.env.PORT || 3000)));
