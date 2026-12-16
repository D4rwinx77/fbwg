// جسر المدخلات: يحوّل لوحة المفاتيح/اللمس المحلي إلى أعلام على كائن level،
// ويكتب أعلام الخصم القادمة من الشبكة مكان أزراره.
//
// خريطة الأزرار المستخرجة من كود اللعبة:
//   الولد الناري:  LEFT=37 / RIGHT=39 / UP=38      -> l_pressed / r_pressed / u_pressed
//   فتاة الماء:    A=65   / D=68   / W=87 (أو F/H/T) -> l_pressed2 / r_pressed2 / u_pressed2
//   P=80 إيقاف مؤقت (معطّل في الأونلاين حالياً حتى لا تنفصل الحالة)

window.FWBGInput = (function () {
  const FLAG_OF = { left: 'l', right: 'r', up: 'u' };
  const KEYS = {
    host: { 37: 'left', 39: 'right', 38: 'up' },          // أسهم الولد الناري
    guest: { 65: 'left', 68: 'right', 87: 'up' },          // W/A/D فتاة الماء
  };
  // الأعلام التي يكتبها كل دور على كائن level
  const FLAGS = {
    host: { left: 'l_pressed', right: 'r_pressed', up: 'u_pressed' },
    guest: { left: 'l_pressed2', right: 'r_pressed2', up: 'u_pressed2' },
  };

  const Bridge = {
    level: null,               // كائن مرحلة اللعبة (يُعثر عليه بالمسح)
    myFlags: { left: false, right: false, up: false },
    remoteFlags: { left: false, right: false, up: false },

    init(net) {
      this.net = net;
      net.onRemoteInput = (k) => { this.remoteFlags = Object.assign({ left: false, right: false, up: false }, k); };

      // اعتراض الأزرار في طور الالتقاط (قبل محرك اللعبة) ومنع وصول مفاتيح الخصم محلياً
      window.addEventListener('keydown', (e) => this.onKey(e, true), true);
      window.addEventListener('keyup', (e) => this.onKey(e, false), true);
      // عند تبديل التبويب: أرسل إفلات كل الأزرار حتى لا "يعلق" زر عند الخصم
      window.addEventListener('blur', () => this.releaseAll());

      // البحث الدوري عن كائن level + كتابة الأعلام باستمرار
      const hunt = setInterval(() => {
        if (!this.level) this.level = this.findLevel();
        if (this.level) this.apply();
      }, 50);
    },

    onKey(e, down) {
      const myMap = KEYS[this.net.role] || {};
      const otherMap = KEYS[this.net.role === 'host' ? 'guest' : 'host'] || {};
      const code = e.keyCode;
      if (myMap[code] !== undefined) {
        e.preventDefault(); e.stopPropagation();
        this.setLocal(myMap[code], down);
      } else if (otherMap[code] !== undefined || code === 80) {
        // مفتاح خصم أو P: لا تدعه يؤثر على محاكاة هذه النسخة
        e.preventDefault(); e.stopPropagation();
      }
    },

    // اللمس يستدعي هذه مباشرة
    setLocal(dir, down) {
      down = !!down;
      if (this.myFlags[dir] === down) return;
      this.myFlags[dir] = down;
      this.apply();
      this.net.sendInput(this.myFlags);
    },

    releaseAll() {
      let changed = false;
      for (const k of ['left', 'right', 'up']) if (this.myFlags[k]) { this.myFlags[k] = false; changed = true; }
      this.apply();
      if (changed) this.net.sendInput(this.myFlags);
    },

    apply() {
      const L = this.level;
      if (!L) return;
      const F = FLAGS[this.net.role] || FLAGS.host;
      const RF = this.net.role === 'host' ? FLAGS.guest : FLAGS.host;
      for (const dir of ['left', 'right', 'up']) {
        L[F[dir]] = this.myFlags[dir];
        L[RF[dir]] = this.remoteFlags[dir];
      }
    },

    // مسح محدود العمق تحت كائن Stage بحثاً عن كائن يحمل أعلام اللعبة
    findLevel() {
      const root = window.__fwbgStage;
      if (!root) return null;
      const seen = new Set();
      const queue = [[root, 0]];
      while (queue.length) {
        const [obj, depth] = queue.shift();
        if (!obj || typeof obj !== 'object' || seen.has(obj) || depth > 5) continue;
        seen.add(obj);
        if (Object.prototype.hasOwnProperty.call(obj, 'u_pressed') &&
            Object.prototype.hasOwnProperty.call(obj, 'r_pressed') &&
            Object.prototype.hasOwnProperty.call(obj, 'pause')) {
          return obj;
        }
        let props;
        try { props = Object.keys(obj); } catch { continue; }
        for (const k of props) {
          if (k === '__proto__' || k === 'constructor') continue;
          let v;
          try { v = obj[k]; } catch { continue; }
          if (v && typeof v === 'object' && !Array.isArray(v)) queue.push([v, depth + 1]);
        }
      }
      return null;
    },
  };
  return Bridge;
})();
