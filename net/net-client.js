// عميل WebSocket: الاتصال، الغرفة، الأدوار، وتمرير الرسائل
window.FWBGNet = (function () {
  const Net = {
    ws: null,
    role: null,      // 'host' = الولد الناري (أسهم) | 'guest' = فتاة الماء (W/A/D أو لمس)
    room: null,
    started: false,  // وصلنا إشارة start (لاعبان اثنان)
    onRemoteInput: null,  // function(flags) — أزرار الخصم وصلت
    onPeerLeft: null,
    onStatus: null,       // function(text) — لشريط الحالة

    status(txt) { if (this.onStatus) this.onStatus(txt); },

    connect(roomCode) {
      this.room = roomCode;
      const proto = location.protocol === 'https:' ? 'wss' : 'ws';
      const url = `${proto}://${location.host}`;
      this.status('جار الاتصال بالسيرفر…');
      const ws = new WebSocket(url);
      this.ws = ws;

      ws.onopen = () => {
        this.status('متصل — في انتظار لاعب ثانٍ…');
        ws.send(JSON.stringify({ t: 'join', room: roomCode }));
      };
      ws.onmessage = (ev) => {
        let msg;
        try { msg = JSON.parse(ev.data); } catch { return; }
        switch (msg.t) {
          case 'joined':
            this.role = msg.role;
            this.status(msg.role === 'host'
              ? 'أنت: الولد الناري (الأسهم) — انتظر اللاعب الثاني'
              : 'أنت: فتاة الماء (W/A/D أو أزرار اللمس)');
            break;
          case 'start':
            this.started = true;
            this.status('بدأت الجولة — بالتوفيق!');
            break;
          case 'full':
            this.status('الغرفة ممتلئة — جرّب غرفة أخرى');
            break;
          case 'peer-left':
            this.status('غادر اللاعب الآخر');
            if (this.onPeerLeft) this.onPeerLeft();
            break;
          case 'input':
            if (this.onRemoteInput) this.onRemoteInput(msg.k);
            break;
        }
      };
      ws.onclose = () => this.status('انقطع الاتصال — حدّث الصفحة');
      ws.onerror = () => this.status('خطأ في الاتصال');
    },

    sendInput(flags) {
      if (this.ws && this.ws.readyState === 1 && this.started) {
        this.ws.send(JSON.stringify({ t: 'input', k: flags }));
      }
    },
  };
  return Net;
})();
