// Fireboy & Watergirl - lightweight room server (stage 1: create/join/waiting)
"use strict";

const http = require("node:http");
const crypto = require("node:crypto");
const WebSocket = require("ws");

const PORT = Number(process.env.PORT || 3001);
const MAX_PLAYERS = 4;
const rooms = new Map();
const clients = new Map();

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "content-type": "application/json" });
    return res.end(JSON.stringify({ ok: true, rooms: rooms.size }));
  }
  res.writeHead(200, { "content-type": "text/plain" });
  res.end("FBWG room server is running. WebSocket endpoint: /ws\n");
});

const wss = new WebSocket.Server({ server, path: "/ws", maxPayload: 2048 });

function send(ws, type, data = {}) {
  if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify({ type, ...data }));
}

function roomSnapshot(room) {
  return {
    code: room.code,
    hostId: room.hostId,
    maxPlayers: MAX_PLAYERS,
    players: [...room.players.values()].map(p => ({
      id: p.id,
      name: p.name,
      isHost: p.id === room.hostId
    }))
  };
}

function broadcastRoom(room) {
  const message = JSON.stringify({ type: "room_update", room: roomSnapshot(room) });
  for (const player of room.players.values()) {
    if (player.ws.readyState === WebSocket.OPEN) player.ws.send(message);
  }
}

function makeCode() {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let code;
  do {
    code = Array.from({ length: 6 }, () => alphabet[crypto.randomInt(alphabet.length)]).join("");
  } while (rooms.has(code));
  return code;
}

function cleanName(value) {
  const name = String(value || "").replace(/[<>\u0000-\u001f]/g, "").trim().slice(0, 18);
  return name || "Player";
}

function leaveRoom(ws) {
  const state = clients.get(ws);
  if (!state || !state.roomCode) return;

  const room = rooms.get(state.roomCode);
  clients.set(ws, { ...state, roomCode: null, playerId: null });
  if (!room) return;

  room.players.delete(state.playerId);
  if (room.players.size === 0) {
    rooms.delete(room.code);
    return;
  }
  if (room.hostId === state.playerId) {
    room.hostId = room.players.keys().next().value;
  }
  broadcastRoom(room);
}

function fail(ws, code, message) {
  send(ws, "error", { code, message });
}

wss.on("connection", ws => {
  clients.set(ws, { roomCode: null, playerId: null });

  ws.on("message", raw => {
    let msg;
    try { msg = JSON.parse(raw.toString()); }
    catch { return fail(ws, "BAD_MESSAGE", "Invalid message."); }

    const state = clients.get(ws);
    if (!state) return;

    if (msg.type === "create_room") {
      if (state.roomCode) leaveRoom(ws);
      const code = makeCode();
      const id = crypto.randomUUID();
      const room = { code, hostId: id, players: new Map() };
      room.players.set(id, { id, name: cleanName(msg.name), ws });
      rooms.set(code, room);
      clients.set(ws, { roomCode: code, playerId: id });
      send(ws, "room_created", { room: roomSnapshot(room) });
      broadcastRoom(room);
      return;
    }

    if (msg.type === "join_room") {
      const code = String(msg.code || "").toUpperCase().replace(/[^A-Z0-9]/g, "").slice(0, 6);
      const room = rooms.get(code);
      if (!room) return fail(ws, "ROOM_NOT_FOUND", "Room code not found.");
      if (room.players.size >= MAX_PLAYERS) return fail(ws, "ROOM_FULL", "This room is full.");
      if (state.roomCode) leaveRoom(ws);

      const id = crypto.randomUUID();
      room.players.set(id, { id, name: cleanName(msg.name), ws });
      clients.set(ws, { roomCode: code, playerId: id });
      send(ws, "room_joined", { room: roomSnapshot(room) });
      broadcastRoom(room);
      return;
    }

    if (msg.type === "leave_room") {
      leaveRoom(ws);
      send(ws, "left_room");
      return;
    }

    fail(ws, "UNKNOWN_ACTION", "Unknown room action.");
  });

  ws.on("close", () => leaveRoom(ws));
  ws.on("error", () => leaveRoom(ws));
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`FBWG room server listening on http://0.0.0.0:${PORT}`);
});
