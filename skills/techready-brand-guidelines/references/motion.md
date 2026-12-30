# TechReady motion and interaction (Stage)

One easing for everything: `var(--ease-out)` = `cubic-bezier(0.22, 1, 0.36, 1)`. Every pattern below degrades to a static, fully readable page without JS and under `prefers-reduced-motion: reduce`.

In Astro, put scripts in a `<script>` tag inside the component (bundled, runs once). Use `is:inline` only when the script must run before hydration.

## 1. Scroll reveal

```css
.reveal { opacity: 0; transform: translateY(32px); transition: opacity var(--dur-slow) var(--ease-out), transform var(--dur-slow) var(--ease-out); }
.reveal.in { opacity: 1; transform: none; }

/* Hero animates on load, never waits for JS */
.hero .reveal { animation: rise .8s var(--ease-out) both; }
.hero .wrap > :nth-child(2) { animation-delay: .06s; }
.hero .wrap > :nth-child(3) { animation-delay: .12s; }
.hero .wrap > :nth-child(4) { animation-delay: .18s; }
.hero .wrap > :nth-child(5) { animation-delay: .24s; }
@keyframes rise { from { opacity: 0; transform: translateY(32px); } to { opacity: 1; transform: none; } }
@keyframes fade { from { opacity: 0; } to { opacity: 1; } }

@media (prefers-reduced-motion: reduce) {
  .reveal { transform: none; transition: opacity .4s var(--ease-out); }
  .hero .reveal { animation-name: fade; }
}
```

```js
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
const reveals = document.querySelectorAll('.reveal:not(.hero .reveal)');
if (reduce || !('IntersectionObserver' in window)) {
  reveals.forEach((el) => el.classList.add('in'));
} else {
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); }
  }, { threshold: 0.14, rootMargin: '0px 0px -40px 0px' });
  reveals.forEach((el) => io.observe(el));
}
```

If JS can fail before running, add `<html class="no-js">` and `.no-js .reveal { opacity: 1; transform: none; }`, removing the class in the head.

## 2. Tagline words lighting up

A single strong sentence, centered, `48px` 600. Words start at 28% ink and light up one by one when the sentence scrolls into view.

```css
.tagline p { max-width: var(--measure); margin: 0 auto; text-align: center; font-size: 48px; line-height: 1.12; font-weight: 600; letter-spacing: -0.03em; text-wrap: balance; }
.tagline .word { display: inline-block; color: rgba(245,245,243,0.28); transition: color var(--dur-base) var(--ease-out); }
.tagline .word.lit { color: var(--color-ink); }
@media (max-width: 620px) { .tagline p { font-size: 30px; line-height: 36px; } }
```

```js
const tag = document.getElementById('taglineText');
if (tag) {
  const words = tag.textContent.trim().split(/\s+/);
  tag.setAttribute('aria-label', tag.textContent.trim());
  tag.innerHTML = words.map((w) => `<span class="word" aria-hidden="true">${w}</span>`).join(' ');
  const spans = tag.querySelectorAll('.word');
  const light = () => spans.forEach((s, i) => setTimeout(() => s.classList.add('lit'), i * 55));
  if (reduce || !('IntersectionObserver' in window)) spans.forEach((s) => s.classList.add('lit'));
  else {
    const wo = new IntersectionObserver(([e]) => { if (e.isIntersecting) { light(); wo.disconnect(); } }, { threshold: 0.5 });
    wo.observe(tag);
  }
}
```

Only feed it trusted static text (it writes `innerHTML`).

## 3. Nav state on scroll

```js
const nav = document.getElementById('nav');
const onScroll = () => nav.classList.toggle('scrolled', scrollY > 24);
onScroll();
addEventListener('scroll', onScroll, { passive: true });
```

## 4. Mobile menu

```css
.mobile-menu { position: fixed; inset: 0; z-index: 90; display: flex; flex-direction: column; justify-content: center; gap: var(--space-200); padding: var(--space-700) var(--space-500); background: rgba(5,5,5,0.92); backdrop-filter: blur(22px); opacity: 0; pointer-events: none; transition: opacity .4s var(--ease-out); }
.mobile-menu.open { opacity: 1; pointer-events: auto; }
.mobile-menu a { font-size: 30px; line-height: 36px; font-weight: 600; letter-spacing: -0.02em; color: var(--color-ink); opacity: 0; transform: translateY(24px); }
.mobile-menu.open a { animation: linkin .5s var(--ease-out) forwards; }
.mobile-menu.open a:nth-child(2) { animation-delay: .06s; } /* +0.06s per link */
.mobile-menu a.m-cta { color: var(--color-red); }
@keyframes linkin { to { opacity: 1; transform: none; } }
.menu-toggle span { display: block; width: 18px; height: 1.6px; margin: 4px auto; background: var(--color-ink); border-radius: 2px; transition: transform .4s var(--ease-out), opacity .3s var(--ease-out); }
.menu-toggle[aria-expanded="true"] span:nth-child(1) { transform: translateY(5.6px) rotate(45deg); }
.menu-toggle[aria-expanded="true"] span:nth-child(2) { opacity: 0; }
.menu-toggle[aria-expanded="true"] span:nth-child(3) { transform: translateY(-5.6px) rotate(-45deg); }
@media (prefers-reduced-motion: reduce) { .mobile-menu.open a { animation: none; opacity: 1; transform: none; } }
```

```js
const toggle = document.getElementById('menuToggle');
const menu = document.getElementById('mobileMenu');
const setMenu = (open) => {
  toggle.setAttribute('aria-expanded', String(open));
  toggle.setAttribute('aria-label', open ? 'Close menu' : 'Open menu');
  menu.classList.toggle('open', open);
  document.body.style.overflow = open ? 'hidden' : '';
};
toggle.addEventListener('click', () => setMenu(toggle.getAttribute('aria-expanded') !== 'true'));
menu.querySelectorAll('a').forEach((a) => a.addEventListener('click', () => setMenu(false)));
addEventListener('keydown', (e) => { if (e.key === 'Escape') setMenu(false); });
```

## 5. FAQ accordion

```js
document.querySelectorAll('.q').forEach((q) => {
  const btn = q.querySelector('button');
  const ans = q.querySelector('.ans');
  btn.addEventListener('click', () => {
    const open = q.getAttribute('aria-expanded') === 'true';
    q.setAttribute('aria-expanded', String(!open));
    btn.setAttribute('aria-expanded', String(!open));
    ans.style.maxHeight = open ? '0px' : `${ans.scrollHeight}px`;
  });
});
```

## 6. Live dot and media progress

```css
.dot-live { width: 6px; height: 6px; border-radius: 999px; background: var(--color-red); animation: pulse 2.4s var(--ease-out) infinite; }
@keyframes pulse { 50% { opacity: 0.35; } }
.reel-track { flex: 1; height: 2px; background: rgba(255,255,255,0.16); border-radius: 999px; overflow: hidden; }
.reel-track span { display: block; height: 100%; background: var(--color-red); transform-origin: left; transform: scaleX(0); }
```

Use the live dot for "now on stage", "live", "tickets selling fast". Stop it (`animation: none; opacity: .4`) when the media is paused.

## 7. Animated showreel (canvas or video)

The Stage hero can carry a 16:9 "teaser" loop: a dark conference hall, warm light beams (`rgb(255,238,220)`, additive blending), red stage edge line, silhouettes of the audience with rim light, dust in the beams, vignette and ~4% film grain. Title cards fade in centered in Poppins 700 (first in red, then off-white) with a thin red underline.

Requirements for any looping media:
- Pause/play button (red circular 32px, `--color-on-red` icon) with an updated `aria-label`.
- Stop rendering when off-screen (IntersectionObserver) and when the user pauses; start paused under reduced motion.
- `devicePixelRatio` capped at 2; ResizeObserver to resize; redraw once `document.fonts.ready` resolves.
- `role="img"` + `aria-label` describing the scene on the canvas.
- Prefer a real edition video (YouTube nocookie or self-hosted MP4 with poster) when one exists; the canvas is a placeholder before the first edition footage.

## 8. Hover vocabulary

| Element | Hover | Active |
|---------|-------|--------|
| Primary / ghost button | `translateY(-2px)`, darker red / brighter border | `scale(0.98)` |
| Card, speaker, round table | `translateY(-4px)`, red-tinted (or white 18%) border, next surface | `scale(0.98)` on link cards |
| Arrow link | arrow `translateX(4px)`, text to `--color-ink` | - |
| Nav link | `--color-ink` + `rgba(255,255,255,0.05)` pill | - |
| FAQ icon | - | rotates 45°, turns red when open |
