/* FBWG online rooms - stage 1: create, join and wait */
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
  const levelLabel = $("or-level");
  const startBtn = $("or-start");
  const createBtn = $("or-create");
  const joinBtn = $("or-join");
  const leaveBtn = $("or-leave");

  let socket = null;
  let currentRoom = null;

  function setStatus(message, isError) {
    status.textContent = message;
    status.classList.toggle("error", !!isError);
  }

  function setBusy(busy) {
    createBtn.disabled = busy;
    joinBtn.disabled = busy;
  }

  function serverUrl() {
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
    roomCode.textContent = room.code;
    count.textContent = room.players.length + " / " + room.maxPlayers;
    const level = room.level || null;
    levelLabel.textContent = level ? ("Level " + (level.number == null ? "?" : level.number) + (level.name ? " — " + level.name : "")) : "Level: not detected";
    startBtn.hidden = !room.isHost || room.started;
    startBtn.disabled = room.players.length < 2 || !level || room.started;
    const level = room.level || null;
    levelLabel.textContent = level ? ("Level " + level.number + (level.name ? " — " + level.name : "")) : "Level: waiting for host selection";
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

    setStatus(room.players.length === 1
      ? "Waiting for another player to join..."
      : "Players connected. More friends can join this room.");
    showRoom(true);
  }

  function handleMessage(message) {
    if (message.type === "room_created" || message.type === "room_joined" || message.type === "room_update") {
      renderRoom(message.room);
    } else if (message.type === "room_started") {\n      if (message.room) renderRoom(message.room);\n      setStatus("Host started the room.");\n    } else if (message.type === "room_started") {
      if (message.room) renderRoom(message.room);
      setStatus("Host started the room.");
    } else if (message.type === "left_room") {
      currentRoom = null;
      showRoom(false);
      setStatus("You left the room.");
    } else if (message.type === "error") {
      setStatus(message.message || "Room error.", true);
      setBusy(false);
    }
  }

  function getCurrentLevel() {
    const info = window.FBWGCurrentLevelInfo;
    if (!info) return null;
    const number = Number(info.id);
    return {
      number: Number.isFinite(number) ? number : null,
      name: String(info.name || info.title || info.filename || "").slice(0, 80),
      filename: String(info.filename || "").slice(0, 120)
    };
  }

  async function runRoomAction(action) {
    setBusy(true);
    setStatus("Connecting...");
    try {
      await connect();
      const name = nameInput.value.trim() || "Player";
      if (action === "create") send({ type: "create_room", name, level: getCurrentLevel() });
      else send({ type: "join_room", name, code: codeInput.value.trim() });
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
  });\n\n  leaveBtn.addEventListener("click", () => {
    try { send({ type: "leave_room" }); } catch (_) {}
    currentRoom = null;
    showRoom(false);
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
})();
