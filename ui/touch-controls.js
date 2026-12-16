// أزرار لمس للهاتف: يسار / قفز / يمين — تعمل على الأجهزة السعوية تلقائياً
window.FWBGTouch = (function () {
  function build(bridge) {
    const isTouch = ('ontouchstart' in window) || navigator.maxTouchPoints > 0;
    if (!isTouch) return; // الحاسوب: لا حاجة للأزرار

    const bar = document.createElement('div');
    bar.id = 'fwbg-touch';
    bar.innerHTML =
      '<div class="tbtn" data-dir="left">◀</div>' +
      '<div class="tbtn" data-dir="up">▲</div>' +
      '<div class="tbtn" data-dir="right">▶</div>';
    document.body.appendChild(bar);

    const style = document.createElement('style');
    style.textContent = `
      #fwbg-touch {
        position: fixed; left: 0; right: 0; bottom: 2vh;
        display: flex; justify-content: space-between;
        padding: 0 4vw; z-index: 9999; pointer-events: none;
      }
      #fwbg-touch .tbtn {
        pointer-events: auto;
        width: 17vmin; height: 17vmin; border-radius: 50%;
        background: rgba(255,255,255,0.18);
        border: 2px solid rgba(255,255,255,0.45);
        color: #fff; font-size: 7vmin; line-height: 16vmin;
        text-align: center; user-select: none; -webkit-user-select: none;
        touch-action: none;
      }
      #fwbg-touch .tbtn:active { background: rgba(255,255,255,0.45); }
    `;
    document.head.appendChild(style);

    // دعم اللمس المتعدد: كل زر يتبع pointerId الخاص به
    const active = new Map();
    bar.addEventListener('pointerdown', (e) => {
      const btn = e.target.closest('.tbtn');
      if (!btn) return;
      e.preventDefault();
      btn.setPointerCapture(e.pointerId);
      active.set(e.pointerId, btn.dataset.dir);
      bridge.setLocal(btn.dataset.dir, true);
    });
    const end = (e) => {
      const dir = active.get(e.pointerId);
      if (!dir) return;
      active.delete(e.pointerId);
      bridge.setLocal(dir, false);
    };
    bar.addEventListener('pointerup', end);
    bar.addEventListener('pointercancel', end);
  }
  return { build };
})();
