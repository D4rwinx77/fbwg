(function () {
  var N = window.FBWGNet = {on: false, go: false, me: 0, rk: [0, 0, 0]}, ws, level, lvl = 0, tick;

  // ---------- إيقاف موسيقى القائمة MenuMusic ----------
  function stopMenuMusic() {
    var g = window.Phaser && Phaser.GAMES[0];
    if (g && g.sound && g.sound._sounds) {
      g.sound._sounds.forEach(function (s) {
        if (s && s.isPlaying && /menu/i.test(s.key || "")) {
          try { s.stop(); } catch (e) {}
        }
      });
    }
    document.querySelectorAll("audio").forEach(function (a) {
      try {
        if (!a.paused && /menu/i.test(a.src)) {
          a.pause();
          a.currentTime = 0;
        }
      } catch (e) {}
    });
  }

  // ---------- إظهار القوائم بعد الضغط على PLAY فقط ----------
  function showMenusOnce() {
    if (document.body.classList.contains("playing")) return;
    document.body.classList.add("playing");
    stopMenuMusic();
  }

  // The first PLAY belongs to the loading/portal screen.
  // When it finishes, Phaser enters "menu" (where the French "Jouer" button lives).
  // Reveal the multiplayer controls at that point, before the user clicks "Jouer".
  var playWatch = setInterval(function () {
    var g = window.Phaser && Phaser.GAMES[0];
    if (!g || !g.state) return;

    var currentState = String(g.state.current || "").toLowerCase();
    if (currentState === "menu") {
      clearInterval(playWatch);
      showMenusOnce();

      // Skip the main menu (Jouer / settings) and open the level-selection screen.
      try {
        var temple = g.progress.get("temples")[0];
        g.currentTemple = temple;
        g.state.add("levelMenu", require("States/LevelMenu/LevelMenu"));
        g.state.start("levelMenu", true, false, temple);
      } catch (e) {
        console.error("Could not open the level-selection screen:", e);
      }
    }
  }, 150);
  // --------------------------------------------------------

  var ui = document.createElement("div"); ui.id = "net";
  ui.style.cssText = "position:fixed;right:8px;top:104px;z-index:99999;background:#1d1a10ee;color:#f6e7b0;border:2px solid #c9a94a;border-radius:12px;padding:10px;font:14px sans-serif;max-width:210px;text-align:center";
  document.body.appendChild(ui);

  var burger = document.createElement("button");
  burger.id = "burger";
  burger.textContent = "☰";
  burger.setAttribute("aria-label", "Toggle Online menu");
  burger.setAttribute("aria-controls", "net");
  burger.setAttribute("aria-expanded", "true");
  burger.title = "Show / hide Online menu";
  burger.style.cssText = "position:fixed;right:8px;top:56px;z-index:99999;width:44px;height:40px;font-size:22px;background:#1d1a10ee;color:#f6e7b0;border:2px solid #c9a94a;border-radius:10px;cursor:pointer";
  burger.onclick = function () {
    var closed = ui.classList.toggle("net-closed");
    burger.setAttribute("aria-expanded", String(!closed));
    burger.blur();
  };
  document.body.appendChild(burger);

  function show(text, items) {
    ui.innerHTML = "";
    var d = document.createElement("div"); d.textContent = text; ui.appendChild(d);
    (items || []).forEach(function (i) {
      var b = document.createElement(i[1] ? "button" : "input");
      b.style.margin = "4px";
      b.disabled = !!i[2];
      if (i[1]) {
        b.textContent = i[0];
        b.onclick = function () { b.blur(); i[1](); };
      } else {
        b.id = "code";
        b.placeholder = i[0];
        b.size = 8;
      }
      ui.appendChild(b);
    });
  }

  function send(m) { ws && ws.readyState === 1 && ws.send(JSON.stringify(m)); }

  function menu(note) {
    show(note || "Online", [
      ["Create room", pick],
      ["Room code"],
      ["Join room", function () {
        var code = document.getElementById("code").value.trim();
        connect({t: "join", code: code});
      }]
    ]);
  }

  function game() { return window.Phaser && Phaser.GAMES[0]; }
  function levels() {
    var g = game(), t = g && g.progress && g.progress.get("temples");
    return t && t[0].levels;
  }

  function pick() {
    if (!levels()) return menu("Game still loading, try again.");
    show("Choose a level", levels().map(function (l, i) {
      return [String(i + 1), function () { connect({t: "create", level: i}); }];
    }));
  }

  var names = ["Fireboy", "Watergirl", "Soap Girl", "Ooze Boy"],
      players = [], round = 0, host = 0, won = false, left = 0;

  var over = document.createElement("div");
  over.style.cssText = "position:fixed;inset:0;z-index:99998;background:#000a;display:none;align-items:center;justify-content:center;flex-direction:column;color:#f6e7b0;font:22px sans-serif";
  document.body.appendChild(over);

  function load() {
    stopMenuMusic();
    var g = game();
    over.style.display = "none";
    won = false;
    N.rk = [];
    g.currentTemple = g.currentTemple || g.progress.get("temples")[0];
    if (level && g.state.current !== "menu" && g.state.current !== "levelMenu") {
      level.levelData = levels()[lvl];
      level.localRetry.call(level);
    } else {
      g.state.add("level", require("States/Level/Level"));
      g.state.start("level", true, false, levels()[lvl]);
    }
    level = null;
  }

  function leave(note) { N.on = false; alert(note); location.reload(); }

  function panel() {
    over.innerHTML = "";
    over.style.display = "flex";
    var t = document.createElement("div");
    t.textContent = N.me === host ? "Level complete!" : "Level complete! Waiting for the host…";
    over.appendChild(t);
    if (N.me !== host) return;
    [
      ["Next level", lvl + 1 < levels().length && function () { send({t: "next", level: lvl + 1}); }],
      ["Quit", function () { send({t: "quit"}); }]
    ].forEach(function (i) {
      if (!i[1]) return;
      var btn = document.createElement("button");
      btn.textContent = i[0];
      btn.style.cssText = "font:20px sans-serif;margin:8px;padding:8px 24px";
      btn.onclick = i[1];
      over.appendChild(btn);
    });
  }

  function lobby(code, count) {
    var mine = N.chars[N.me], solo = N.seats.length < 2;
    var list = N.seats.map(function (s) {
      return (names[N.chars[s]] || "choosing…") + (s === N.me ? " (you)" : "");
    }).join(", ");
    var buttons = names.map(function (name, c) {
      var taken = c !== mine && N.chars.indexOf(c) >= 0;
      return [name + (c === mine ? " ✓" : taken ? " (taken)" : ""), function () { send({t: "pick", char: c}); }, taken];
    });
    if (!solo && mine !== null) buttons.push(["Ready", function () { send({t: "ready"}); }]);
    buttons.push(["Leave", function () { location.reload(); }]);
    var next = mine === null ? "Choose your character." : solo ? "" : count || "Press Ready.";
    show("Room " + code + " · " + N.seats.length + "/4: " + list + ". " + (solo ? "Waiting " + left + "s. " : "") + next, buttons);
  }

  var code = "";
  function connect(first) {
    if (!levels()) return menu("Game still loading, try again.");
    ws = new WebSocket((location.protocol === "https:" ? "wss://" : "ws://") + location.host + "/ws");
    ws.onopen = function () { send(first); };
    ws.onclose = function () { if (N.on) leave("Connection lost."); else menu("Cannot reach the room server."); };
    ws.onmessage = function (e) {
      var m = JSON.parse(e.data);
      if (m.t === "error") {
        ws.onclose = null;
        ws.close();
        menu(m.text);
      } else if (m.t === "room") {
        document.getElementById("pm").hidden = true;
        ui.hidden = false;
        burger.hidden = false;
        ui.classList.remove("net-closed");
        var moved = String(m.seats) !== String(N.seats);
        N.on = true; N.go = false; N.me = m.me; N.seats = m.seats; N.chars = m.chars;
        host = m.host; lvl = m.level; code = m.code;
        if (moved) load();
        if (moved) {
          clearInterval(tick); left = 30;
          if (N.seats.length < 2) tick = setInterval(function () { left > 0 && left--; lobby(code); }, 1000);
        }
        lobby(code, m.ready ? m.ready + "/" + m.seats.length + " ready." : "");
      } else if (m.t === "ready") {
        lobby(code, m.count + "/" + m.of + " ready.");
      } else if (m.t === "timeout") {
        leave("Nobody joined in 30 seconds.");
      } else if (m.t === "load") {
        clearInterval(tick);
        N.seats = m.seats; N.chars = m.chars; lvl = m.level; round = m.round; N.go = true;
        load();
        show("Room " + code + " · playing", [["Leave room", function () { location.reload(); }]]);
        ui.classList.add("net-closed");
      } else if (m.t === "quit") {
        leave("The host ended the game.");
      } else if (m.t === "left") {
        host = m.host; remove(m.seat);
        if (over.style.display !== "none") panel();
      } else if (level && m.r === round) {
        receive(m);
      }
    };
  }

  function remove(seat) {
    var p = players[seat];
    if (!N.go || !p || !level) return;
    p.gone = true;
    p.pers.sprite.visible = false; p.pers.body.data.SetActive(false);
    p.door.gone = true; p.door.sprite.visible = false; p.door.body.data.SetActive(false);
    level.checkEndGame();
  }

  function receive(m) {
    var p = players[m.from];
    if (m.t === "s" && p && !p.gone) {
      N.rk[m.from] = m.k;
      var body = p.pers.body, dx = m.x - body.x, dy = m.y - body.y,
          f = Math.abs(dx) + Math.abs(dy) > 64 ? 1 : .3;
      body.x += dx * f; body.y += dy * f;
      body.velocity.x = m.vx; body.velocity.y = m.vy;
    } else if (m.t === "dead" && p && !level.ended) {
      p.pers.realKill();
    } else if (m.t === "win" && m.from === host && !level.ended) {
      won = true;
      players.forEach(function (q) { q.door.isUp = true; });
      level.checkEndGame();
    } else if (m.t === "retry" && m.from === host) {
      level.localRetry.call(level);
    }
  }

  N.canWin = function () { return !N.on || N.me === host || won; };

  N.attach = function (l, list) {
    if (!N.on) return;
    stopMenuMusic();
    level = l; players = []; won = false; over.style.display = "none";
    N.seats.forEach(function (seat, i) {
      var p = players[seat] = {pers: list[i].pers, door: list[i].door};
      var kill = p.pers.kill.bind(p.pers);
      p.pers.realKill = kill;
      p.pers.kill = seat !== N.me ? function () {} : function () {
        if (!p.pers.isDead) send({t: "dead", r: round});
        return kill();
      };
    });
    var finish = l.animateFinish, retry = l.retry;
    l.animateFinish = function () {
      if (N.me === host) send({t: "win", r: round});
      setTimeout(panel, 3000);
      return finish.apply(l, arguments);
    };
    l.localRetry = retry;
    l.retry = function () {
      if (N.me === host) { send({t: "retry", r: round}); return retry.apply(l, arguments); }
    };
  };

  setInterval(function () {
    var mine = players[N.me];
    if (!N.go || !level || level.ended || !mine) return;
    var p = mine.pers;
    players.forEach(function (q) {
      if (q.gone) { q.pers.sprite.x = p.sprite.x; q.pers.sprite.y = p.sprite.y; }
    });
    send({
      t: "s", r: round,
      x: p.body.x, y: p.body.y,
      vx: p.body.velocity.x, vy: p.body.velocity.y,
      k: [p.cursors.up.isDown, p.cursors.left.isDown, p.cursors.right.isDown]
    });
  }, 50);

  menu();
})();