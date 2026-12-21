// Fireboy & Watergirl online room server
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
const wss = new WebSocket.Server({ server, path: "/ws", maxPayload: 4096 });

function send(ws, type, data = {}) {
  if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify({ type, ...data }));
}
function cleanName(value) {
  return String(value || "").replace(/[<>\u0000-\u001f]/g, "").trim().slice(0, 18) || "Player";
}
function cleanLevel(value) {
  if (!value || typeof value !== "object") return null;
  const filename = String(value.filename || "").replace(/[^a-zA-Z0-9_.-]/g, "").slice(0, 120);
  if (!filename) return null;
  const number = value.number == null ? "?" : String(value.number).slice(0, 12);
  return {
    number,
    name: String(value.name || ("Level " + number)).slice(0, 80),
    filename,
    id: value.id == null ? null : String(value.id).slice(0, 40),
    required: Number(value.required || 0),
    type: String(value.type || "normal").slice(0, 24),
    totalDiamonds: Number(value.totalDiamonds || 0),
    templeId: value.templeId == null ? null : String(value.templeId).slice(0, 80)
  };
}
function snapshot(room, viewerId) {
  return {
    code: room.code,
    hostId: room.hostId,
    isHost: viewerId === room.hostId,
    level: room.level,
    started: room.started,
    maxPlayers: MAX_PLAYERS,
    players: [...room.players.values()].map(p => ({
      id: p.id, name: p.name, isHost: p.id === room.hostId
    }))
  };
}
function broadcast(room, type = "room_update") {
  for (const player of room.players.values()) send(player.ws, type, { room: snapshot(room, player.id) });
}
function makeCode() {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
  let code;
  do { code = Array.from({ length: 6 }, () => alphabet[crypto.randomInt(alphabet.length)]).join(""); }
  while (rooms.has(code));
  return code;
}
function leaveRoom(ws) {
  const state = clients.get(ws);
  if (!state || !state.roomCode) return;
  const room = rooms.get(state.roomCode);
  clients.set(ws, { roomCode: null, playerId: null });
  if (!room) return;
  room.players.delete(state.playerId);
  if (!room.players.size) { rooms.delete(room.code); return; }
  if (room.hostId === state.playerId) {
    room.hostId = room.players.keys().next().value;
    room.started = false;
  }
  broadcast(room);
}
function fail(ws, code, message) { send(ws, "error", { code, message }); }

wss.on("connection", ws => {
  clients.set(ws, { roomCode: null, playerId: null });
  ws.on("message", raw => {
    let msg;
    try { msg = JSON.parse(raw.toString()); } catch (_) { return fail(ws, "BAD_MESSAGE", "Invalid message."); }
    const state = clients.get(ws);
    if (!state) return;

    if (msg.type === "create_room") {
      if (state.roomCode) leaveRoom(ws);
      const code = makeCode();
      const id = crypto.randomUUID();
      const room = { code, hostId: id, level: null, started: false, players: new Map() };
      room.players.set(id, { id, name: cleanName(msg.name), ws });
      rooms.set(code, room);
      clients.set(ws, { roomCode: code, playerId: id });
      send(ws, "room_created", { room: snapshot(room, id) });
      return;
    }

    if (msg.type === "join_room") {
      const code = String(msg.code || "").toUpperCase().replace(/[^A-Z0-9]/g, "").slice(0, 6);
      const room = rooms.get(code);
      if (!room) return fail(ws, "ROOM_NOT_FOUND", "Room code not found.");
      if (room.started) return fail(ws, "ROOM_STARTED", "This room has already started.");
      if (room.players.size >= MAX_PLAYERS) return fail(ws, "ROOM_FULL", "This room is full.");
      if (state.roomCode) leaveRoom(ws);
      const id = crypto.randomUUID();
      room.players.set(id, { id, name: cleanName(msg.name), ws });
      clients.set(ws, { roomCode: code, playerId: id });
      send(ws, "room_joined", { room: snapshot(room, id) });
      broadcast(room);
      return;
    }

    if (msg.type === "set_level") {
      const room = state.roomCode && rooms.get(state.roomCode);
      if (!room) return fail(ws, "NOT_IN_ROOM", "You are not in a room.");
      if (room.hostId !== state.playerId) return fail(ws, "NOT_HOST", "Only the host can choose the room level.");
      if (room.started) return fail(ws, "ROOM_STARTED", "The room has already started.");
      const level = cleanLevel(msg.level);
      if (!level) return fail(ws, "BAD_LEVEL", "The selected level is invalid.");
      room.level = level;
      broadcast(room);
      return;
    }

    if (msg.type === "start_room") {
      const room = state.roomCode && rooms.get(state.roomCode);
      if (!room) return fail(ws, "NOT_IN_ROOM", "You are not in a room.");
      if (room.hostId !== state.playerId) return fail(ws, "NOT_HOST", "Only the host can start the room.");
      if (!room.level || room.players.size < 2) return fail(ws, "NOT_READY", "Choose a level and wait for another player.");
      if (room.started) return fail(ws, "ALREADY_STARTED", "The room has already started.");
      room.started = true;
      broadcast(room, "room_started");
      return;
    }

    if (msg.type === "player_state") {
      const room = state.roomCode && rooms.get(state.roomCode);
      if (!room || !room.players.has(state.playerId) || !msg.state || typeof msg.state !== "object") return;
      const fields = ["x", "y", "angle", "vx", "vy"];
      const playerState = {};
      for (const field of fields) {
        const value = Number(msg.state[field]);
        if (!Number.isFinite(value) || Math.abs(value) > 1000) return;
        playerState[field] = value;
      }
      for (const player of room.players.values()) {
        if (player.id !== state.playerId) send(player.ws, "player_state", { state: playerState });
      }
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

server.listen(PORT, "0.0.0.0", () => console.log("FBWG room server listening on port " + PORT));
