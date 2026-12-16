// سيرفر الأونلاين للعبة: ملفات ثابتة + WebSocket + غرف من لاعبين
// التشغيل:  npm install ws   ثم   node server.js   ثم افتح http://IP-الحاسوب:8080
const http = require('http');
const fs = require('fs');
const path = require('path');
const { WebSocketServer } = require('ws');

const PORT = process.env.PORT || 8080;
const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.woff': 'font/woff',
  '.ttf': 'font/ttf',
  '.ico': 'image/x-icon',
};

// ---------- خادم الملفات الثابتة ----------
const server = http.createServer((req, res) => {
  let p = decodeURIComponent((req.url || '/').split('?')[0]);
  if (p === '/') p = '/index.html';
  const file = path.normalize(path.join(__dirname, p));
  if (!file.startsWith(__dirname)) { res.writeHead(403); return res.end(); }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); return res.end('Not found'); }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(file).toLowerCase()] || 'application/octet-stream' });
    res.end(data);
  });
});

// ---------- غرف اللاعبين ----------
const wss = new WebSocketServer({ server });
const rooms = new Map(); // code -> Map(ws -> meta)

wss.on('connection', (ws) => {
  let roomCode = null;

  const leave = () => {
    if (!roomCode) return;
    const room = rooms.get(roomCode);
    if (!room) return;
    room.delete(ws);
    for (const other of room.keys()) {
      other.send(JSON.stringify({ t: 'peer-left' }));
    }
    if (room.size === 0) rooms.delete(roomCode);
    console.log(`[room ${roomCode}] player left, ${room.size} remaining`);
  };

  ws.on('close', leave);
  ws.on('error', leave);

  ws.on('message', (raw) => {
    let msg;
    try { msg = JSON.parse(raw); } catch { return; }

    if (msg.t === 'join') {
      const code = String(msg.room || 'TEST').slice(0, 12).toUpperCase();
      if (!rooms.has(code)) rooms.set(code, new Map());
      const room = rooms.get(code);
      if (room.size >= 2) { ws.send(JSON.stringify({ t: 'full' })); return; }
      const role = room.size === 0 ? 'host' : 'guest'; // host = الولد الناري، guest = فتاة الماء
      room.set(ws, { role });
      roomCode = code;
      ws.send(JSON.stringify({ t: 'joined', role, room: code }));
      if (room.size === 2) {
        for (const [s, m] of room) s.send(JSON.stringify({ t: 'start' }));
        console.log(`[room ${code}] both players ready`);
      }
      return;
    }

    // بقية الرسائل: ترحيل إلى الآخر في نفس الغرفة
    if (!roomCode) return;
    const room = rooms.get(roomCode);
    if (!room) return;
    for (const [other] of room) {
      if (other !== ws && other.readyState === 1) other.send(raw.toString());
    }
  });
});

server.listen(PORT, '0.0.0.0', () => {
  const nets = require('os').networkInterfaces();
  console.log(`\nاللعبة تعمل على المنفذ ${PORT} — افتح من نفس الجهاز: http://localhost:${PORT}`);
  for (const name of Object.keys(nets)) {
    for (const n of nets[name] || []) {
      if (n.family === 'IPv4' && !n.internal) {
        console.log(`من هاتف على نفس الواي فاي:  http://${n.address}:${PORT}?room=TEST`);
      }
    }
  }
  console.log('');
});
