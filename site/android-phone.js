// <android-phone turnable><img></android-phone>: the Android mockup from Magic UI (MIT,
// https://magicui.design/r/android.json), ported from React to a custom element.
// `turnable` lets you turn it by dragging or with the arrow keys.
const REST = { x: 3, y: -14 };
const clamp = (v, max) => Math.max(-max, Math.min(max, v));

const template = `
<style>
  :host { display: block; aspect-ratio: 380 / 830; perspective: 1200px; }
  :host([turnable]) { cursor: grab; touch-action: pan-y; user-select: none; }
  :host([turnable].is-dragging) { cursor: grabbing; }
  :host(:focus-visible) { outline: 3px solid #a85600; outline-offset: 10px; border-radius: 44px; }
  /* The first shadow is the phone's side, the second is its shadow on the page. */
  .body { position: relative; width: 100%; height: 100%;
    transform: rotateX(var(--rx, 0deg)) rotateY(var(--ry, 0deg));
    filter: drop-shadow(var(--depth, 0px) 0 0 #000) drop-shadow(0 24px 28px rgb(30 28 25 / 0.28));
    transition: transform 0.4s ease-out; }
  :host(.is-dragging) .body { transition: none; }
  @media (prefers-reduced-motion: reduce) { .body { transition: none; } }
  svg { display: block; width: 100%; height: 100%; }
  /* The screen, in shares of the 380x830 frame. */
  ::slotted(img) { position: absolute; left: 2.368%; top: 1.687%; width: 94.737%; height: 96.386%;
    object-fit: cover; border-radius: 9.2% / 3.1%; pointer-events: none; }
  .camera { position: absolute; left: 47.9%; top: 2.53%; width: 3.68%; aspect-ratio: 1; border-radius: 50%; background: #121110; }
</style>
<div class="body">
<svg viewBox="0 0 380 830" aria-hidden="true">
  <path fill="#2b2825" d="M376 153h2a2 2 0 0 1 2 2v94a2 2 0 0 1-2 2h-2zM376 301h2a2 2 0 0 1 2 2v48a2 2 0 0 1-2 2h-2z"/>
  <path fill="#2b2825" d="M0 42C0 18.8 18.8 0 42 0H336C359.2 0 378 18.8 378 42V788C378 811.2 359.2 830 336 830H42C18.8 830 0 811.2 0 788Z"/>
  <path fill="#121110" d="M2 43C2 22 19 5 40 5H338C359 5 376 22 376 43V787C376 808 359 825 338 825H40C19 825 2 808 2 787Z"/>
  <rect x="9" y="14" width="360" height="800" rx="33" ry="25" fill="#faf6ee"/>
</svg>
<slot></slot>
<span class="camera"></span>
</div>`;

customElements.define('android-phone', class extends HTMLElement {
  constructor() {
    super();
    this.attachShadow({ mode: 'open' }).innerHTML = template;
  }

  connectedCallback() {
    if (!this.hasAttribute('turnable') || this.turn) return;
    this.tabIndex = 0;
    this.setAttribute('role', 'group');
    this.setAttribute('aria-label', 'Phone. Drag it or press the arrow keys to turn it. Escape resets it.');
    let { x, y } = REST;
    let drag = null;
    this.turn = (nx, ny) => {
      x = clamp(nx, 16);
      y = clamp(ny, 28);
      this.style.setProperty('--rx', `${x}deg`);
      this.style.setProperty('--ry', `${y}deg`);
      this.style.setProperty('--depth', `${-y * 0.3}px`);
    };
    this.turn(x, y);

    this.addEventListener('pointerdown', (e) => {
      drag = { px: e.clientX, py: e.clientY, x, y };
      this.setPointerCapture(e.pointerId);
      this.classList.add('is-dragging');
    });
    this.addEventListener('pointermove', (e) => {
      if (drag) this.turn(drag.x - (e.clientY - drag.py) * 0.2, drag.y + (e.clientX - drag.px) * 0.3);
    });
    for (const type of ['pointerup', 'pointercancel']) {
      this.addEventListener(type, () => {
        drag = null;
        this.classList.remove('is-dragging');
      });
    }
    this.addEventListener('dblclick', () => this.turn(REST.x, REST.y));
    this.addEventListener('keydown', (e) => {
      const step = { ArrowLeft: [0, -6], ArrowRight: [0, 6], ArrowUp: [4, 0], ArrowDown: [-4, 0] }[e.key];
      if (step) this.turn(x + step[0], y + step[1]);
      else if (e.key === 'Escape') this.turn(REST.x, REST.y);
      else return;
      e.preventDefault();
    });
  }
});
