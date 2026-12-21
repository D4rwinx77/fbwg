/* Fireboy & Watergirl online co-op client */
(function () {
  "use strict";

  const panel = document.getElementById("online-room");
  if (!panel) return;

  const $ = id => document.getElementById(id);
  const status = $("or-status");
  const form = $("or-form");
  const roomView = $("or-room");
  const nameInput = $("or-name");
  const codeInput = $("or-code");
  const playersList = $("or-players");
  const roomCode = $("or-room-code");
  const count = $("or-count");
  const levelLabel = $("or-level");
  const startBtn = $("or-start");
  const createBtn = $("or-create");
  const joinBtn = $("or-join");
  const leaveBtn = $("or-leave");

  let socket = null;
  let currentRoom = null;
  let loadingRoomLevel = null;
  let lastStateSent = 0;

  function setStatus(message, isError) {
    status.textContent = message;
    status.classList.toggle("error", !!isError);
  }

  function setBusy(busy) {
    createBtn.disabled = busy;
    joinBtn.disabled = busy;
  }

  function serverUrl() {
    const configured = window.FBWG_ROOM_SERVER ||
      new URLSearchParams(location.search).get("roomServer");
    if (configured) {
      let value = String(configured).trim().replace(/\\/$/, "");
      if (!/^wss?:\\/\\//i.test(value)) {
        value = (location.protocol === "https:" ? "wss://" : "ws://") + value;
      } else {
        value = value.replace(/^http:/i, "ws:").replace(/^https:/i, "wss:");
      }
      return value.endsWith("/ws") ? value : value + "/ws";
    }
    const scheme = location.protocol === "https:" ? "wss:" : "ws:";
    return scheme + "//" + location.hostname + ":3001/ws";
  }

  function connect() {
    return new Promise((resolve, reject) => {
      if (socket && socket.readyState === WebSocket.OPEN) return resolve(socket);
      if (socket && socket.readyState === WebSocket.CONNECTING) {
        socket.addEventListener("open", () => resolve(socket), { once: true });
        socket.addEventListener("error", () => reject(new Error("Could not connect to room server.")), { once: true });
        return;
      }
      const ws = new WebSocket(serverUrl());
      socket = ws;
      ws.addEventListener("open", () => resolve(ws), { once: true });
      ws.addEventListener("error", () => reject(new Error("Room server is offline. Start the Node.js server first.")), { once: true });
      ws.addEventListener("message", event => {
        let message;
        try { message = JSON.parse(event.data); } catch (_) { return; }
        handleMessage(message);
      });
      ws.addEventListener("close", () => {
        currentRoom = null;
        showRoom(false);
        setBusy(false);
        setStatus("Disconnected from room server.", true);
      });
    });
  }

  function send(message) {
    if (!socket || socket.readyState !== WebSocket.OPEN) throw new Error("Not connected to room server.");
    socket.send(JSON.stringify(message));
  }

  function showRoom(show) {
    form.hidden = show;
    roomView.hidden = !show;
  }

  function renderRoom(room) {
    currentRoom = room;
    window.FBWGOnlineRole = room.isHost ? "host" : "guest";
    window.FBWGOnlinePlayerCount = room.players.length;
    if (typeof window.FBWGApplyOnlinePlayerMode === "function") {
      const activeLevel = window.FBWGCurrentOnlineLevel || (window.FBWGGame && window.FBWGGame.level);
      if (activeLevel) window.FBWGApplyOnlinePlayerMode(activeLevel);
    }
    roomCode.textContent = room.code;
    count.textContent = room.players.length + " / " + room.maxPlayers;
    const level = room.level;
    levelLabel.textContent = level
      ? "Level " + level.number + (level.name ? " — " + level.name : "")
      : "Choose a level in the game to publish it to the room.";
    startBtn.hidden = !room.isHost || room.started;
    startBtn.disabled = room.players.length < 2 || !level || room.started;
    playersList.replaceChildren();
    room.players.forEach(player => {
      const item = document.createElement("li");
      const name = document.createElement("span");
      name.textContent = player.name;
      item.appendChild(name);
      if (player.isHost) {
        const host = document.createElement("small");
        host.textContent = "HOST";
        item.appendChild(host);
      }
      playersList.appendChild(item);
    });
    showRoom(true);
    setBusy(false);
  }

  function handleMessage(message) {
    if (message.type === "room_created") {
      renderRoom(message.room);
      setStatus("Room created. Opening the level selection...");
      if (typeof window.FBWGOpenOnlineLevelSelection === "function") {
        const opened = window.FBWGOpenOnlineLevelSelection();
        if (!opened) setStatus("Room created. Open Play and choose a temple, then select a level.");
      } else {
        setStatus("Room created. Open Play and choose a level.");
      }
      return;
    }

    if (message.type === "room_joined" || message.type === "room_update") {
      renderRoom(message.room);
      if (message.room.level && !message.room.isHost) loadRoomLevel(message.room.level);
      else if (!message.room.level) setStatus("Joined room. Waiting for the host to choose a level.");
      return;
    }

    if (message.type === "player_state") {
      applyRemoteState(message.state);
      return;
    }

    if (message.type === "room_started") {
      if (message.room) renderRoom(message.room);
      setStatus("Host started the room.");
      window.dispatchEvent(new CustomEvent("fbwg-online-started", { detail: message.room }));
      return;
    }

    if (message.type === "left_room") {
      currentRoom = null;
      showRoom(false);
      setBusy(false);
      setStatus("You left the room.");
      return;
    }

    if (message.type === "error") {
      setStatus(message.message || "Room error.", true);
      setBusy(false);
    }
  }

  function selectedLevelInfo(data) {
    if (!data || !data.filename) return null;
    const game = window.FBWGGame;
    const temple = game && game.currentTemple;
    const levels = temple && Array.isArray(temple.levels) ? temple.levels : [];
    let index = levels.findIndex(level => level.filename === data.filename || (level.id != null && level.id === data.id));
    const number = index >= 0 ? index + 1 : (Number.isFinite(Number(data.id)) ? Number(data.id) : "?");
    return {
      number,
      name: String(data.name || data.title || "Level " + number).slice(0, 80),
      filename: String(data.filename).slice(0, 120),
      id: data.id == null ? null : data.id,
      required: Number(data.required || 0),
      type: String(data.type || "normal").slice(0, 24),
      totalDiamonds: Number(data.totalDiamonds || 0),
      templeId: temple && temple.id != null ? String(temple.id).slice(0, 80) : null
    };
  }

  function publishSelectedLevel(data) {
    if (!currentRoom || !currentRoom.isHost) return;
    const level = selectedLevelInfo(data);
    if (!level) {
      setStatus("Could not read the selected level information.", true);
      return;
    }
    try {
      send({ type: "set_level", level });
      setStatus("Level " + level.number + " selected. Waiting for players...");
    } catch (error) {
      setStatus(error.message, true);
    }
  }

  function onlineLevel() {
    return window.FBWGCurrentOnlineLevel || (window.FBWGGame && window.FBWGGame.level) || null;
  }

  function applyRemoteState(state) {
    const level = onlineLevel();
    if (!state || !level || !window.FBWGOnlineRole || !window.box2d) return;
    const remote = window.FBWGOnlineRole === "host" ? level.pers2 : level.pers1;
    const body = remote && remote.body && remote.body.data;
    if (!body || ![state.x, state.y, state.angle, state.vx, state.vy].every(Number.isFinite)) return;
    try {
      body.SetTransform(new box2d.b2Vec2(state.x, state.y), state.angle);
      body.SetLinearVelocity(new box2d.b2Vec2(state.vx, state.vy));
    } catch (_) {}
  }

  function syncLocalPlayer(now) {
    requestAnimationFrame(syncLocalPlayer);
    if (!currentRoom || currentRoom.players.length < 2 || !socket || socket.readyState !== WebSocket.OPEN ||
        !window.FBWGOnlineRole || now - lastStateSent < 50) return;
    const level = onlineLevel();
    const local = level && (window.FBWGOnlineRole === "host" ? level.pers1 : level.pers2);
    const body = local && local.body && local.body.data;
    if (!body || typeof body.GetPosition !== "function") return;
    const position = body.GetPosition();
    const velocity = body.GetLinearVelocity();
    lastStateSent = now;
    try {
      send({ type: "player_state", state: {
        x: position.x, y: position.y, angle: body.GetAngle(),
        vx: velocity.x, vy: velocity.y
      }});
    } catch (_) {}
  }

  requestAnimationFrame(syncLocalPlayer);

  function loadRoomLevel(level) {
    const key = level.templeId + ":" + level.filename;
    if (loadingRoomLevel === key) return;
    const game = window.FBWGGame;
    if (!game) return;
    if (window.FBWGCurrentLevelInfo && window.FBWGCurrentLevelInfo.filename === level.filename) return;
    loadingRoomLevel = key;
    if (typeof window.FBWGLoadOnlineLevel === "function") {
      const loaded = window.FBWGLoadOnlineLevel(level);
      if (!loaded) {
        loadingRoomLevel = null;
        setStatus("Room joined. Open the same temple to load Level " + level.number + ".", true);
      } else {
        setStatus("Loading host's Level " + level.number + "...");
      }
    }
  }

  async function runRoomAction(action) {
    setBusy(true);
    setStatus("Connecting to room server...");
    try {
      await connect();
      const name = nameInput.value.trim();
      if (!name) {
        setStatus("Enter your player name first.", true);
        setBusy(false);
        nameInput.focus();
        return;
      }
      if (action === "create") {
        setStatus("Sending room creation request...");
        send({ type: "create_room", name });
      } else {
        const code = codeInput.value.trim().toUpperCase();
        if (!/^[A-Z0-9]{6}$/.test(code)) throw new Error("Enter the 6-character room code.");
        setStatus("Joining room " + code + "...");
        send({ type: "join_room", name, code });
      }
    } catch (error) {
      setStatus(error.message, true);
      setBusy(false);
    }
  }

  createBtn.addEventListener("click", () => runRoomAction("create"));
  joinBtn.addEventListener("click", () => {
    if (!/^[A-Za-z0-9]{6}$/.test(codeInput.value.trim())) {
      setStatus("Enter the 6-character room code.", true);
      return;
    }
    runRoomAction("join");
  });

  startBtn.addEventListener("click", () => {
    if (!currentRoom || !currentRoom.isHost || startBtn.disabled) return;
    try { send({ type: "start_room" }); } catch (error) { setStatus(error.message, true); }
  });

  leaveBtn.addEventListener("click", () => {
    try { send({ type: "leave_room" }); } catch (_) {}
    currentRoom = null;
    showRoom(false);
    setBusy(false);
  });

  $("or-copy").addEventListener("click", async () => {
    if (!currentRoom) return;
    try {
      await navigator.clipboard.writeText(currentRoom.code);
      setStatus("Room code copied.");
    } catch (_) {
      setStatus("Your room code is " + currentRoom.code);
    }
  });

  codeInput.addEventListener("input", () => {
    codeInput.value = codeInput.value.toUpperCase().replace(/[^A-Z0-9]/g, "").slice(0, 6);
  });

  window.FBWGOnLevelChosen = publishSelectedLevel;
  window.FBWGOnlineRole = null;
  window.FBWGOnlinePlayerCount = 0;
  window.addEventListener("fbwg-online-level-loaded", () => { loadingRoomLevel = null; });
})();
