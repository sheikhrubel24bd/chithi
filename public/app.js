const $ = s => document.querySelector(s);
let me = localStorage.u, tk = localStorage.t, peer = null, ws, mode = 'login', timer;
const api = async (p, body) => {
  const r = await fetch('/api/' + p, { method: body ? 'POST' : 'GET', headers: { 'Content-Type': 'application/json', Authorization: 'Bearer ' + tk }, body: body && JSON.stringify(body) });
  const d = await r.json().catch(() => ({}));
  if (!r.ok) { if (r.status === 401 && tk) logout(); throw new Error(d.error || 'কিছু একটা ভুল হয়েছে'); }
  return d;
};
const logout = () => { localStorage.clear(); location.reload(); };
const time = t => new Date(t).toLocaleTimeString('bn-BD', { hour: 'numeric', minute: '2-digit' });
const el = (tag, cls, txt) => { const e = document.createElement(tag); if (cls) e.className = cls; if (txt != null) e.textContent = txt; return e; };

$('#sw').onclick = e => {
  e.preventDefault(); mode = mode === 'login' ? 'register' : 'login';
  $('#go').textContent = mode === 'login' ? 'লগইন করুন' : 'অ্যাকাউন্ট খুলুন';
  $('#sw').textContent = mode === 'login' ? 'নতুন অ্যাকাউন্ট খুলুন' : 'আগে থেকেই অ্যাকাউন্ট আছে? লগইন করুন';
  $('#err').textContent = '';
};
$('#form').onsubmit = async e => {
  e.preventDefault();
  try {
    const d = await api(mode, { username: $('#u').value.trim().toLowerCase(), password: $('#p').value });
    localStorage.u = me = d.username; localStorage.t = tk = d.token; boot();
  } catch (x) { $('#err').textContent = x.message; }
};
$('#out').onclick = logout;
$('#back').onclick = () => { $('#app').classList.remove('open'); peer = null; };

function row(name, sub) {
  const li = el('li'); if (name === peer) li.className = 'on';
  const m = el('div', 'meta'); m.append(el('b', '', name)); if (sub) m.append(el('span', '', sub));
  li.append(el('div', 'av', name[0]), m); li.onclick = () => open(name); return li;
}
async function chats() {
  if ($('#q').value.trim()) return;
  const c = await api('chats'), l = $('#list'); l.replaceChildren();
  if (!c.length) l.append(el('div', 'hint', 'এখনো কোনো চিঠি নেই। উপরে ইউজারনেম লিখে কাউকে খুঁজুন।'));
  c.forEach(x => l.append(row(x.peer, x.last)));
}
$('#q').oninput = () => {
  clearTimeout(timer); const q = $('#q').value.trim().toLowerCase();
  if (!q) return chats();
  timer = setTimeout(async () => {
    const r = await api('users?q=' + encodeURIComponent(q)), l = $('#list'); l.replaceChildren();
    if (!r.length) l.append(el('div', 'hint', 'এই নামে কাউকে পাওয়া যায়নি।'));
    r.forEach(u => l.append(row(u)));
  }, 250);
};
function bubble(m) {
  const b = el('div', 'b' + (m.from === me ? ' mine' : ''), m.text); b.append(el('time', '', time(m.at)));
  $('#msgs').append(b); $('#msgs').scrollTop = 1e9;
}
async function open(name) {
  peer = name; $('#who').textContent = name; $('#app').classList.add('open');
  $('#empty').hidden = true; $('.top').hidden = false; $('#send').hidden = false;
  $('#msgs').replaceChildren(); (await api('messages/' + name)).forEach(bubble); $('#t').focus();
  $('#q').value = ''; chats();
}
$('#send').onsubmit = e => {
  e.preventDefault(); const text = $('#t').value.trim();
  if (text && peer && ws.readyState === 1) { ws.send(JSON.stringify({ to: peer, text })); $('#t').value = ''; }
};
function connect() {
  ws = new WebSocket((location.protocol === 'https:' ? 'wss://' : 'ws://') + location.host + '/?token=' + tk);
  ws.onmessage = e => { const m = JSON.parse(e.data); if (m.from === peer || m.to === peer) bubble(m); chats(); };
  ws.onclose = () => tk && setTimeout(connect, 2000);
}
function boot() {
  $('#auth').hidden = true; $('#app').hidden = false; $('#me').textContent = me; connect(); chats();
}
if (tk && me) boot();
