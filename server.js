"use strict";
const http = require("node:http"), fs = require("node:fs"), path = require("node:path"), { WebSocketServer } = require("ws");
const PORT = process.env.PORT || 8000, rooms = new Map();
const types = { ".html": "text/html", ".js": "text/javascript", ".json": "application/json", ".css": "text/css", ".png": "image/png", ".jpg": "image/jpeg", ".mp3": "audio/mpeg", ".ogg": "audio/ogg" };
const server = http.createServer((req, res) => {
  let p;
  try { p = decodeURIComponent(req.url.split("?")[0]); } catch { p = "/."; }
  const file = path.join(__dirname, p === "/" ? "index.html" : p), rel = path.relative(__dirname, file);
  if (rel.split(path.sep).some(s => s.startsWith(".") || s === "node_modules")) return res.writeHead(403).end();
  fs.readFile(file, (err, data) => err ? res.writeHead(404).end() : res.writeHead(200, { "content-type": types[path.extname(file)] || "application/octet-stream" }).end(data));
});
const send = (ws, m) => ws && ws.readyState === 1 && ws.send(JSON.stringify(m));
new WebSocketServer({ server, path: "/ws", maxPayload: 2048 }).on("connection", ws => {
  ws.on("error", () => {});
  ws.on("message", raw => {
    let m; try { m = JSON.parse(raw); } catch { return; }
    if (!m) return;
    const r = rooms.get(ws.code);
    if (m.t === "create" && !r) {
      let code; do code = String(Math.floor(1000 + Math.random() * 9000)); while (rooms.has(code));
      const room = { code, players: [null, null, null, null], chars: [null, null, null, null], host: 0, level: Number(m.level) || 0, playing: false };
      rooms.set(code, room); enter(room, ws);
    } else if (m.t === "join" && !r) {
      const room = rooms.get(String(m.code));
      const why = !room ? "No room with that code." : room.playing ? "That game has already started." : !room.players.includes(null) ? "That room is full." : "";
      if (why) return send(ws, { t: "error", text: why });
      enter(room, ws);
    } else if (r) {
      if (m.t === "pick" && !r.playing) {
        // Only a free character can be taken; the first request wins.
        if ([0, 1, 2, 3].includes(m.char) && !r.chars.includes(m.char)) { r.chars[ws.seat] = m.char; ws.ready = false; }
        update(r);
      } else if (m.t === "ready" && !r.playing && r.chars[ws.seat] !== null) {
        ws.ready = true; tell(r, { t: "ready", count: here(r).filter(p => p.ready).length, of: here(r).length }); begin(r);
      } else if (m.t === "next" && ws.seat === r.host && r.playing) {
        r.level = Number(m.level) || 0; load(r);
      } else if (m.t === "quit" && ws.seat === r.host) {
        tell(r, { t: "quit" });
      } else if (["s", "dead", "win", "retry"].includes(m.t)) {
        here(r).forEach(p => p !== ws && send(p, { ...m, from: ws.seat }));
      }
    }
  });
  ws.on("close", () => {
    const r = rooms.get(ws.code);
    if (!r) return;
    r.players[ws.seat] = null; r.chars[ws.seat] = null;
    if (!here(r).length) { clearTimeout(r.timer); return rooms.delete(r.code); }
    if (r.host === ws.seat) r.host = here(r)[0].seat;
    update(r); tell(r, { t: "left", seat: ws.seat, host: r.host }); begin(r);
  });
});
const here = r => r.players.filter(Boolean);
const tell = (r, m) => here(r).forEach(p => send(p, m));
const seats = r => here(r).map(p => p.seat);
function enter(r, ws) {
  ws.seat = r.players.indexOf(null); ws.code = r.code; ws.ready = false; r.players[ws.seat] = ws;
  update(r);
}
// Lobby news, plus the 30 second limit while someone is alone.
function update(r) {
  if (r.playing) return;
  here(r).forEach(p => send(p, { t: "room", code: r.code, me: p.seat, host: r.host, seats: seats(r), chars: r.chars, ready: here(r).filter(q => q.ready).length, level: r.level }));
  if (here(r).length > 1) { clearTimeout(r.timer); r.timer = null; }
  else if (!r.timer) r.timer = setTimeout(() => { tell(r, { t: "timeout" }); here(r).forEach(p => { p.code = null; }); rooms.delete(r.code); }, 30000);
}
function begin(r) {
  if (!r.playing && here(r).length > 1 && here(r).every(p => p.ready)) load(r);
}
function load(r) {
  r.playing = true; r.round = (r.round || 0) + 1;
  tell(r, { t: "load", level: r.level, seats: seats(r), chars: r.chars, round: r.round });
}
if (require.main === module) server.listen(PORT, () => console.log("Open http://localhost:" + PORT));
module.exports = server;
