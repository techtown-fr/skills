# TechReady components

All snippets assume `templates/style.css` is loaded. Classic snippets match the live Astro site; Stage snippets go inside `[data-theme="stage"]` / `.theme-stage`.

## Contents

1. Buttons (Classic, Stage) + Astro component
2. Navigation (Stage glass pill)
3. Hero (Classic, Stage)
4. Section head, stats, cards, steps
5. Speaker card (Classic, Stage)
6. Round-table replay card
7. Pricing / sponsoring tiers
8. Partners strip
9. FAQ accordion
10. Final CTA panel
11. Footer
12. Ambient decor: dots, beams, glows, band, rings (Stage, 2027 site)

Share visuals (OG, social, JSON-LD) live in `share-visuals.md`.

---

## 1. Buttons

### Classic

```css
.cta-buttons { display: flex; gap: 2rem; justify-content: center; margin-top: 3rem; }
.button {
  display: inline-block; padding: 0.75rem 1.5rem;
  font-size: 1rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px;
  text-decoration: none; border: 1px solid white; border-radius: var(--radius-sm);
  transition: all 0.3s ease;
}
.primary { background: var(--color-red); color: white; border-color: var(--color-red); box-shadow: var(--shadow-red-glow); }
.primary:hover { background: var(--color-red-hover); border-color: var(--color-red-hover); box-shadow: 0 0 25px rgba(255,82,82,0.5); transform: translateY(-2px); }
.secondary { background: transparent; color: white; border-color: rgba(255,255,255,0.8); }
.secondary:hover { background: rgba(255,255,255,0.1); transform: translateY(-2px); }
@media (max-width: 768px) {
  .cta-buttons { flex-direction: column; gap: 1rem; padding: 0 2rem; }
  .button { width: 100%; text-align: center; padding: 1rem 1.5rem; }
}
```

Labels: emoji + two-space + label (`🎟️  Get Tickets`, `⭐️  Become a Partner`, `📺  Videos`). Which buttons appear depends on the event phase (see website `AGENTS.md`, "Hero CTA Buttons Evolution").

### Stage

```css
.btn {
  display: inline-flex; align-items: center; justify-content: center; gap: var(--space-75);
  padding: 14px var(--space-300); border: 0; border-radius: var(--radius-full);
  font: 600 16px/1 var(--font-family); cursor: pointer; text-decoration: none;
  transition: transform var(--dur-fast) var(--ease-out), background var(--dur-fast) var(--ease-out),
              border-color var(--dur-fast) var(--ease-out), color var(--dur-fast) var(--ease-out);
}
.btn svg { width: 18px; height: 18px; }
.btn-primary { background: var(--color-red); color: var(--color-on-red); }
.btn-primary:hover { background: var(--color-red-hover); transform: translateY(-2px); }
.btn-ghost { background: transparent; color: var(--color-ink); border: 1px solid var(--ghost-line); }
.btn-ghost:hover { border-color: var(--ghost-line-hover); background: rgba(255,255,255,0.03); transform: translateY(-2px); }
.btn:active { transform: scale(0.98); }
.cta-row { display: flex; gap: var(--space-200); flex-wrap: wrap; justify-content: center; }
```

Trailing arrow icon:

```html
<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
```

### Astro component (both modes)

```astro
---
interface Props {
  href: string;
  variant?: 'primary' | 'ghost';
  event?: string;      // Umami event label
  external?: boolean;
  arrow?: boolean;
}
const { href, variant = 'primary', event, external = false, arrow = false } = Astro.props;
---
<a
  href={href}
  class={`btn btn-${variant}`}
  data-umami-event={event}
  {...(external ? { target: '_blank', rel: 'noopener noreferrer' } : {})}
>
  <slot />
  {arrow && (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
  )}
</a>
<style>/* paste the Stage .btn rules above */</style>
```

---

## 2. Navigation (Stage glass pill)

```html
<a class="skip" href="#main">Skip to content</a>
<nav class="nav" id="nav" aria-label="Main navigation">
  <a class="brand" href="/"><span class="wordmark">TechReady</span><small>2027</small></a>
  <div class="nav-links">
    <a href="#format">Format</a><a href="#speakers">Speakers</a><a href="#tickets">Tickets</a>
    <a href="#partners">Partners</a><a href="#faq">FAQ</a>
  </div>
  <a class="nav-cta" href="#tickets" data-umami-event="Get Tickets">Get tickets</a>
  <button class="menu-toggle" id="menuToggle" aria-label="Open menu" aria-expanded="false" aria-controls="mobileMenu">
    <span></span><span></span><span></span>
  </button>
</nav>
<div class="mobile-menu" id="mobileMenu">…same links… <a class="m-cta" href="#tickets">Get tickets</a></div>
```

```css
.nav {
  position: fixed; z-index: 100; top: var(--space-200); left: 50%; transform: translateX(-50%);
  width: calc(100% - var(--space-400)); max-width: 980px;
  display: flex; align-items: center; justify-content: space-between; gap: var(--space-200);
  padding: var(--space-75) var(--space-75) var(--space-75) var(--space-200);
  background: var(--glass-bg); border: 1px solid var(--glass-line); border-radius: var(--radius-full);
  backdrop-filter: blur(18px) saturate(140%); -webkit-backdrop-filter: blur(18px) saturate(140%);
  transition: background .4s var(--ease-out), box-shadow .4s var(--ease-out);
}
.nav.scrolled { background: var(--glass-bg-strong); box-shadow: 0 10px 40px rgba(0,0,0,0.45); }
.brand { display: flex; align-items: center; gap: var(--space-100); }
.brand .wordmark { color: var(--color-red); font-size: 18px; line-height: 28px; font-weight: 700; letter-spacing: -0.02em; }
.brand small { color: var(--color-ink-mute); font-weight: 500; font-size: 12px; }
.nav-links a { color: var(--color-ink-soft); font-size: 14px; font-weight: 500; padding: var(--space-75) var(--space-100); border-radius: var(--radius-full); }
.nav-links a:hover { color: var(--color-ink); background: rgba(255,255,255,0.05); }
.nav-cta { font-size: 14px; font-weight: 600; padding: var(--space-75) var(--space-200); background: var(--color-red); color: var(--color-on-red); border-radius: var(--radius-full); }
.skip { position: absolute; left: var(--space-200); top: -60px; z-index: 200; background: var(--color-red); color: var(--color-on-red); padding: var(--space-75) var(--space-200); border-radius: var(--radius-sm); font-weight: 600; }
.skip:focus { top: var(--space-200); }
.menu-toggle { display: none; }
@media (max-width: 900px) { .nav-links, .nav .nav-cta { display: none; } .menu-toggle { display: block; } }
```

Mobile menu: `position: fixed; inset: 0; background: rgba(5,5,5,0.92); backdrop-filter: blur(22px)`, links `30px/36px` 600, CTA link in red, links stagger in (see `motion.md`). Hamburger bars morph into an X on `aria-expanded="true"`.

Classic nav: logo SVG left, date + location, links Speakers / Agenda / Partners, blue `--color-primary` Newsletter button. Keep it as-is on the live site.

---

## 3. Hero

### Classic

```css
.hero { min-height: 100vh; display: flex; align-items: center; justify-content: center; text-align: center; padding: 2rem; background: var(--color-bg-dark); color: white; }
.hero h1 { font-size: 4rem; font-weight: 700; color: var(--color-red); margin-bottom: 1rem; }
.main-text { font-size: 1.5rem; opacity: 0.9; }
.sub-text { font-size: 1.2rem; letter-spacing: 2px; text-transform: uppercase; opacity: 0.9; } /* CLOUD • AI • INNOVATION */
.date { font-size: 2.5rem; font-weight: 400; color: var(--color-red); }
.location { font-size: 1.5rem; opacity: 0.9; }
@media (max-width: 768px) { .hero h1 { font-size: 3rem; } .date { font-size: 2rem; } }
```

### Stage

Order: eyebrow chip → h1 promise → lead with bold numbers → CTA row → small note → showreel → stats.

```html
<header class="hero">
  <div class="hero-glow" aria-hidden="true"></div>
  <div class="wrap">
    <span class="eyebrow reveal"><span class="dot"></span> 10 June 2027 · Stereolux, Nantes</span>
    <h1 class="title reveal">One day to gather tech leaders and AI enthusiasts</h1>
    <p class="sub reveal">TechReady brings together <b>500 attendees</b> and <b>30 speakers</b>…</p>
    <div class="cta-row reveal">…</div>
    <p class="hero-note reveal">Early bird at €60, first 100 tickets only</p>
  </div>
</header>
```

```css
.hero { position: relative; padding: 180px 0 var(--space-900); text-align: center; overflow: hidden; }
.hero .wrap { position: relative; z-index: 1; display: flex; flex-direction: column; align-items: center; }
.hero-glow { position: absolute; top: -10%; left: 50%; transform: translateX(-50%); width: 820px; height: 520px; pointer-events: none; background: var(--glow-red); filter: blur(10px); }
.eyebrow { display: inline-flex; align-items: center; gap: var(--space-75); padding: var(--space-75) var(--space-200); border: 1px solid rgba(255,255,255,0.1); background: rgba(255,255,255,0.03); border-radius: var(--radius-full); font-size: 14px; font-weight: 500; color: var(--color-ink-soft); margin-bottom: var(--space-400); }
.eyebrow .dot { width: 6px; height: 6px; border-radius: var(--radius-full); background: var(--color-red); box-shadow: 0 0 0 4px var(--color-red-dim); }
.title { max-width: var(--measure); margin: 0 0 var(--space-300); font-size: 60px; line-height: 1.04; font-weight: 700; letter-spacing: -0.035em; text-wrap: balance; background: var(--text-gradient); -webkit-background-clip: text; background-clip: text; color: transparent; }
.sub { max-width: var(--measure); margin: 0 0 var(--space-500); color: var(--color-ink-soft); font-size: 20px; line-height: 28px; text-wrap: pretty; }
.sub b { color: var(--color-ink); font-weight: 600; }
.hero-note { margin-top: var(--space-300); font-size: 14px; color: var(--color-ink-mute); }
@media (max-width: 620px) { .hero { padding: 150px 0 var(--space-700); } .title { font-size: 36px; line-height: 40px; } .sub { font-size: 18px; } }
```

Showreel frame (video, canvas or YouTube-nocookie embed):

```css
.showreel { width: 100%; margin: var(--space-700) 0 0; padding: var(--space-75); border: 1px solid var(--color-line); border-radius: var(--radius-xl); background: var(--color-surface-1); }
.showreel .screen { position: relative; aspect-ratio: 16 / 9; border-radius: var(--radius-lg); overflow: hidden; background: #000; }
.reel-tag { position: absolute; top: var(--space-200); left: var(--space-200); display: inline-flex; gap: var(--space-75); align-items: center; padding: var(--space-50) var(--space-100); font-size: 12px; font-weight: 600; color: var(--color-ink-soft); background: rgba(0,0,0,0.45); border: 1px solid rgba(255,255,255,0.08); border-radius: var(--radius-full); backdrop-filter: blur(12px); }
```

---

## 4. Section head, stats, cards, steps (Stage)

```css
.block { padding: var(--space-900) 0; }
.section-head { margin-bottom: var(--space-600); }
.kicker { font-size: 14px; font-weight: 600; color: var(--color-red); letter-spacing: 0.02em; }
.h2 { font-size: 36px; line-height: 40px; font-weight: 700; letter-spacing: -0.03em; margin: var(--space-100) 0 var(--space-200); text-wrap: balance; max-width: var(--measure); }
.lead { color: var(--color-ink-soft); font-size: 18px; line-height: 28px; max-width: 560px; text-wrap: pretty; }

.stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: var(--space-100); }
.stat { padding: var(--space-300); border: 1px solid var(--color-line); border-radius: var(--radius-lg); background: var(--color-surface-1); text-align: left; }
.stat .n { font-size: 36px; line-height: 40px; font-weight: 700; letter-spacing: -0.03em; }
.stat .n b { color: var(--color-red); }   /* highlight only the headline number */
.stat .l { margin-top: var(--space-50); font-size: 14px; color: var(--color-ink-mute); }

.card { padding: var(--space-400); border: 1px solid var(--color-line); border-radius: var(--radius-xl); background: var(--color-surface-1); transition: transform var(--dur-base) var(--ease-out), border-color var(--dur-base) var(--ease-out), background var(--dur-base) var(--ease-out); }
.card:hover { transform: translateY(-4px); border-color: var(--color-red-line); background: var(--color-surface-2); }
.icon { width: 44px; height: 44px; border-radius: var(--radius-md); display: grid; place-items: center; margin-bottom: var(--space-300); background: var(--color-red-dim); color: var(--color-red); border: 1px solid rgba(255,82,82,0.24); }
.icon svg { width: 22px; height: 22px; }  /* stroke-width 1.8 */
.card h3 { margin: 0 0 var(--space-75); font-size: 20px; line-height: 28px; font-weight: 600; letter-spacing: -0.01em; }
.card p { margin: 0; color: var(--color-ink-soft); }

.step .num { display: inline-flex; width: 32px; height: 32px; align-items: center; justify-content: center; border-radius: var(--radius-full); background: var(--color-red-dim); color: var(--color-red); font-size: 14px; font-weight: 700; margin-bottom: var(--space-300); }

@media (max-width: 900px) { .stats { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 620px) { .block { padding: var(--space-700) 0; } .h2 { font-size: 30px; line-height: 36px; } }
```

Grids: benefits 2 columns, steps 3, speakers 4, round tables 3, tickets 3, sponsors 4. At ≤900px halve (steps and tickets go to 1); at ≤620px single column except speakers (2).

---

## 5. Speaker card

### Classic (live)

White card, `12px` radius, `--shadow-card`, hover lift `-5px` and `--shadow-card-hover`. Square photo, centered name (`1.15rem`, `--color-text-primary`), title (`0.95rem`, `--color-text-secondary`), company (`1.3rem` 700 `--color-blue-royal`). MC badge: diagonal royal-blue ribbon, 12px bold white text, top-right corner.

### Stage

```css
.speaker { border: 1px solid var(--color-line); border-radius: var(--radius-xl); background: var(--color-surface-1); overflow: hidden; transition: transform var(--dur-base) var(--ease-out), border-color var(--dur-base) var(--ease-out); }
.speaker:hover { transform: translateY(-4px); border-color: rgba(255,255,255,0.18); }
.speaker .ph { aspect-ratio: 1; background: var(--color-surface-2); }
.speaker .ph img { width: 100%; height: 100%; object-fit: cover; }
.speaker .meta { padding: var(--space-200) var(--space-300) var(--space-300); }
.speaker h4 { margin: 0; font-size: 16px; font-weight: 600; }
.speaker p { margin: var(--space-25) 0 0; font-size: 14px; color: var(--color-ink-mute); } /* "Role, Company" */
```

MC in Stage: small red pill tag (`.tag` from tiers) in the top-left of the photo instead of the ribbon.

---

## 6. Round-table replay card (Stage)

```html
<a class="rt" href="https://www.youtube.com/watch?v=…" target="_blank" rel="noopener noreferrer" data-umami-event="Replay">
  <span class="rt-kicker">Round table 2026</span>
  <h3>AI ROI: where do we stand in 2026?</h3>
  <span class="rt-link">Watch the replay <svg …arrow…/></span>
</a>
```

```css
.rt { display: flex; flex-direction: column; gap: var(--space-200); padding: var(--space-400); border: 1px solid var(--color-line); border-radius: var(--radius-xl); background: var(--color-surface-1); transition: transform var(--dur-base) var(--ease-out), border-color var(--dur-base) var(--ease-out); }
.rt:hover { transform: translateY(-4px); border-color: var(--color-red-line); background: var(--color-surface-2); }
.rt-kicker { font-size: 12px; font-weight: 600; color: var(--color-red); }
.rt h3 { flex: 1; margin: 0; font-size: 20px; line-height: 28px; font-weight: 600; text-wrap: balance; }
.rt-link { display: inline-flex; gap: var(--space-75); align-items: center; font-size: 14px; font-weight: 600; color: var(--color-ink-soft); }
.rt-link svg { width: 16px; height: 16px; transition: transform var(--dur-base) var(--ease-out); }
.rt:hover .rt-link { color: var(--color-ink); }
.rt:hover .rt-link svg { transform: translateX(4px); }
```

---

## 7. Pricing / sponsoring tiers

### Stage

```css
.tiers { display: grid; grid-template-columns: repeat(3, 1fr); gap: var(--space-200); }
.tiers-4 { grid-template-columns: repeat(4, 1fr); }
.tier { position: relative; display: flex; flex-direction: column; padding: var(--space-500) var(--space-400); border: 1px solid var(--color-line); border-radius: var(--radius-2xl); background: var(--color-surface-1); }
.tier.feat { border-color: var(--color-red-line-strong); background: var(--color-surface-2); }
.tier .tag { position: absolute; top: var(--space-300); right: var(--space-300); font-size: 12px; font-weight: 600; color: var(--color-on-red); background: var(--color-red); padding: var(--space-50) var(--space-100); border-radius: var(--radius-full); }
.tier .price { margin: var(--space-200) 0 var(--space-100); font-size: 48px; line-height: 1; font-weight: 700; letter-spacing: -0.03em; }
.tier .price small { font-size: 16px; font-weight: 500; color: var(--color-ink-mute); letter-spacing: 0; }
.tier ul { list-style: none; padding: 0; margin: 0 0 var(--space-500); display: flex; flex-direction: column; gap: var(--space-200); flex: 1; }
.tier li { display: flex; gap: var(--space-100); font-size: 14px; color: var(--color-ink-soft); }
.tier li svg { width: 18px; height: 18px; color: var(--color-red); flex-shrink: 0; margin-top: 2px; } /* check: path "M20 6 9 17l-5-5", stroke 2.4 */
.tier .btn { width: 100%; }
.tiers-4 .tier { padding: var(--space-400) var(--space-300); }
.tiers-4 .price { font-size: 36px; line-height: 40px; }
```

Only the featured tier gets `.btn-primary`; the others get `.btn-ghost`. Ticket prices are TTC, sponsor prices HT: always label which. Add a soft follow-up under sponsor tiers: "A question before committing? Book a meeting with the team" linking to the calendar.

### Classic

White package cards, `10px` radius, `0 2px 10px rgba(0,0,0,0.1)`, `4px` top border; featured = `--color-primary` top border + blue-tinted shadow; sold-out = diagonal red ribbon (11px 700 uppercase white). Packages sit on a `.section-blue-noise` background.

---

## 8. Partners strip (Stage)

```css
.logos { padding: var(--space-500) 0; border-block: 1px solid var(--color-line-soft); }
.logos p { text-align: center; color: var(--color-ink-mute); font-size: 12px; letter-spacing: 0.04em; text-transform: uppercase; margin: 0 0 var(--space-300); }
.logo-row { display: flex; flex-wrap: wrap; justify-content: center; align-items: center; gap: var(--space-500) var(--space-700); opacity: 0.8; }
```

Classic partners: grouped by level (Platinum, Gold, Party, Digital) with decreasing logo size, clickable to the partner site.

---

## 9. FAQ accordion (Stage)

```html
<div class="q" aria-expanded="false">
  <button aria-controls="a1">Where and when is TechReady? <svg class="ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg></button>
  <div class="ans" id="a1"><p>…</p></div>
</div>
```

```css
.faq { max-width: 760px; margin: 0 auto; }
.q { border-bottom: 1px solid var(--color-line); }
.q button { width: 100%; display: flex; justify-content: space-between; align-items: center; gap: var(--space-300); padding: var(--space-400) 0; background: none; border: 0; color: var(--color-ink); font: 600 18px/1.4 var(--font-family); text-align: left; cursor: pointer; }
.q .ic { width: 22px; height: 22px; color: var(--color-ink-mute); transition: transform .4s var(--ease-out); }
.q[aria-expanded="true"] .ic { transform: rotate(45deg); color: var(--color-red); }
.q .ans { overflow: hidden; max-height: 0; transition: max-height var(--dur-base) var(--ease-out); }
.q .ans p { margin: 0; padding: 0 0 var(--space-400); color: var(--color-ink-soft); max-width: 640px; }
.q .ans a { color: var(--color-red); text-decoration: underline; text-underline-offset: 3px; }
```

Toggle script in `motion.md`. A native `<details>`/`<summary>` version is also acceptable when no animation is needed.

---

## 10. Final CTA panel (Stage)

```css
.final-inner { position: relative; overflow: hidden; text-align: center; padding: var(--space-900) var(--space-400); border: 1px solid var(--color-line); border-radius: var(--radius-2xl); background: var(--color-surface-2); }
.final-inner .hero-glow { top: -40%; }
.final h2 { position: relative; max-width: var(--measure); margin: 0 auto var(--space-300); font-size: 48px; line-height: 1.05; font-weight: 700; letter-spacing: -0.03em; text-wrap: balance; background: var(--text-gradient); -webkit-background-clip: text; background-clip: text; color: transparent; }
.final p { position: relative; color: var(--color-ink-soft); font-size: 18px; max-width: 520px; margin: 0 auto var(--space-500); }
@media (max-width: 620px) { .final-inner { padding: var(--space-700) var(--space-300); } .final h2 { font-size: 30px; line-height: 36px; } }
```

---

## 11. Footer

Both modes on black. Stage version:

```css
footer { border-top: 1px solid var(--color-line); padding: var(--space-700) 0 var(--space-500); }
.foot-top { display: flex; justify-content: space-between; gap: var(--space-500); flex-wrap: wrap; margin-bottom: var(--space-600); }
.foot-brand p { color: var(--color-ink-mute); font-size: 14px; line-height: 22px; max-width: 300px; }
.foot-col h5 { margin: 0 0 var(--space-200); font-size: 12px; color: var(--color-ink-mute); text-transform: uppercase; letter-spacing: 0.04em; font-weight: 600; }
.foot-col a { display: block; color: var(--color-ink-soft); font-size: 14px; padding: var(--space-50) 0; }
.foot-col a:hover { color: var(--color-ink); }
.foot-bottom { display: flex; justify-content: space-between; flex-wrap: wrap; gap: var(--space-200); padding-top: var(--space-400); border-top: 1px solid var(--color-line-soft); font-size: 12px; color: var(--color-ink-mute); }
```

Required links: Legal Mentions, Code of Conduct, Kit Media, Newsletter (Brevo), contact form, LinkedIn, Bluesky, "© YEAR TechTown". URLs are listed in the website repo `AGENTS.md` ("Default TechReady Links").

---

## 12. Ambient decor (Stage, 2027 site)

Source: `src/styles/global.css` and `src/components/HomePage.astro` in `techready-2027-website`. Each layer is an empty `<div class="deco deco-…" aria-hidden="true">` placed first in its section. `main` sets `isolation: isolate` so `z-index: -1` keeps the decor behind the content. The section clips horizontally (`overflow-x: clip`) and never vertically, so beams and glows can bleed into the next section.

| Layer | Where on the 2027 home | Look |
|-------|------------------------|------|
| `hero-glow` | Hero | Soft red ellipse behind the h1, `0.08` alpha, blurred |
| `deco-dots` | Hero | 32px white dot grid, faded out by an elliptic mask |
| `deco-beam` left + right | Hero (both), steps (right), sponsor meeting (left) | Red conic "spotlight" from the top, rotated ±22°, blurred, fading down |
| `deco-band` | Stats/definition | Wide red ellipse across the section top |
| `deco-glow` left / right / center | Benefits and FAQ (left), tickets and past editions (right), final CTA (center) | 720px red disc, `0.16` alpha, half off-screen |
| `deco-rings` / `deco-rings-wide` | Tagline (wide), Business Night, final CTA | Thin red concentric circles every 90px, hollow centre |

```css
main { isolation: isolate; }
.section, .hero { position: relative; overflow-x: clip; }
.deco { position: absolute; z-index: -1; pointer-events: none; }

.hero-glow {
  position: absolute; width: min(720px, 80%); height: 420px; left: 50%; top: 12%; translate: -50% 0;
  background: radial-gradient(ellipse at center, rgba(255, 82, 82, 0.08), transparent 62%);
  filter: blur(8px); pointer-events: none;
}

.deco-dots {
  inset: 0;
  background-image: radial-gradient(circle, rgba(255, 255, 255, 0.22) 1px, transparent 1.5px);
  background-size: 32px 32px;
  mask-image: radial-gradient(ellipse 60% 55% at 50% 45%, #000 10%, transparent 100%);
}

/* Beams (faisceaux): a narrow conic wedge hanging from the top edge, like a stage spotlight. */
.deco-beam {
  top: -80px; width: 900px; height: 840px; translate: -50% 0; transform-origin: 50% 0;
  background: conic-gradient(from 155deg at 50% 0, transparent, rgba(255, 82, 82, 0.24) 25deg, transparent 50deg);
  mask-image: linear-gradient(to bottom, #000, transparent 90%);
  filter: blur(12px);
}
.deco-beam-left { left: 14%; rotate: -22deg; }
.deco-beam-right { left: 86%; rotate: 22deg; }

.deco-glow { width: 720px; height: 720px; background: radial-gradient(circle, rgba(255, 82, 82, 0.16), transparent 65%); }
.deco-glow-left { left: -360px; top: 6%; }
.deco-glow-right { right: -360px; top: 0; }
.deco-glow-center { left: 50%; bottom: -280px; translate: -50% 0; }

.deco-band {
  top: 0; left: 50%; width: min(1200px, 100%); height: 300px; translate: -50% 0;
  background: radial-gradient(ellipse at center, rgba(255, 82, 82, 0.16), transparent 70%);
}

.deco-rings {
  --hollow: 20%;
  inset: -64px 0;
  background: repeating-radial-gradient(circle at 50% 50%, transparent 0 88px, rgba(255, 82, 82, 0.34) 89px, transparent 90px);
  mask-image: radial-gradient(ellipse closest-side, transparent var(--hollow), #000 calc(var(--hollow) + 25%), transparent 100%);
}
.deco-rings-wide { --hollow: 62%; }

@media (max-width: 620px) {
  .deco-beam { width: 520px; height: 520px; }
  .deco-glow { width: 480px; height: 480px; }
  .deco-glow-left { left: -240px; }
  .deco-glow-right { right: -240px; }
  .deco-rings-wide { --hollow: 82%; }
}
```

Rules:
- One or two layers per section, never all of them. Alternate sides down the page (glow left, beams right, glow right…) so the page breathes.
- Red only, low alpha (0.08 to 0.34). Beams and glows are blurred; rings and dots are crisp but masked.
- Decor is decoration: `aria-hidden="true"`, `pointer-events: none`, no animation.
- The website decor and the share-visual halo (`share-visuals.md`) are two different things. Share visuals use the halo only, no dots, beams or rings.
