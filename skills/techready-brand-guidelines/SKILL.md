---
name: techready-brand-guidelines
description: TechReady conference (techready.live, Nantes, organised by TechTown) brand and design system. Use whenever creating or restyling anything TechReady-branded - the Astro website and its components, MCP App views, landing pages, sponsor or ticket pages, slides, social visuals, OG/share images, emails, badges or signage - even if the user only says "make it look TechReady" or "on-brand for the conference". Covers the live 2026 "Classic" system (dark hero, red wordmark, blue noise sections) and the "Stage" dark editorial direction (all-dark surfaces, red-only accent, pill buttons, glow, scroll reveals). Includes colors, contrast rules, typography, spacing, radius, motion, components, copy voice and logo usage.
metadata:
  author: techtown
  version: "1.1"
license: Proprietary brand assets. LICENSE.txt has complete terms
allowed-tools: Read, Write, Edit, Bash
---

# TechReady Brand Guidelines

TechReady is a one-day conference in Nantes that gathers tech leaders and AI enthusiasts around round tables, talks and an after-party. TechTown organises it. The brand is **black + TechReady red**, set in **Poppins**, with confident, concrete copy.

This skill supersedes the "TechReady Event" colors (`#667EEA`, `#764BA2`) listed in the TechTown brand skill: those are obsolete. The source of truth for tokens is `src/layouts/Layout.astro` in the `techready-YYYY-website` repo, mirrored in `mcp-server/src/theme.css`.

## Two visual modes

| Mode | When | Feel |
|------|------|------|
| **Classic** (live 2026 site) | Editing the existing Astro site, MCP views, anything that must match techready.live today | Black hero, white/light-grey content, blue noise sections, red CTA, uppercase buttons with emoji |
| **Stage** (dark editorial, 2027 direction) | New landing pages, redesigns, teasers, sponsor decks, social visuals, anything where the user asks for something "more modern / premium / dark" | Fully dark surfaces, red is the only accent, pill buttons with dark ink, glass nav, soft red glow, scroll reveals |

Rules of thumb:
- Never mix the modes on the same page. Pick one.
- When editing the current website, stay in **Classic** unless the user asks for the redesign.
- When starting something new and nothing says otherwise, propose **Stage** and say so.

Full token files: `templates/style.css` (CSS, both modes) and `templates/theme.ts` (TypeScript). Component recipes and ambient decor: `references/components.md`. Motion and interaction scripts: `references/motion.md`. OG and social visuals: `references/share-visuals.md`.

## Core identity (both modes)

- **Wordmark**: "TechReady" in Poppins 700, color `#ff5252`, tight tracking (`-0.02em` in Stage). The edition year sits next to it in a muted, smaller weight (e.g. `TechReady 2027`). Never recolor the wordmark blue.
- **Logo mark**: `assets/techready-logo.svg` (350×350, red `#ff5252`). SVG for on-screen display only. For favicons, JSON-LD, OG/meta use raster: `assets/techready-logo-512.png`. OG references: `assets/og-image.jpg` (Classic 2026, 1200×630), `assets/og-stage-2027-1200x630.jpg` and `assets/og-stage-2027-1080x1080.jpg` (Stage 2027).
- **Tagline**: `CLOUD • AI • INNOVATION` (uppercase, `letter-spacing: 2px`, bullets `•` with spaces).
- **Promise line**: "1 day to gather the community of Tech Leaders" (EN) / "Une journée pour réunir les tech leaders et les enthousiastes de l'IA" (FR).
- **Font**: Poppins only (Google Fonts, weights 300-700), fallback `system-ui, sans-serif`. No second typeface.
- **Red = action and identity.** Blue = Classic-only secondary identity. No other hues except external brand colors (LinkedIn `#0072b1`) and partner logos.

## Color

### Classic palette (exact live tokens)

| Token | Value | Usage |
|-------|-------|-------|
| `--color-red` | `#ff5252` | Wordmark, hero date, primary CTA |
| `--color-red-hover` | `#ff3838` | Red hover |
| `--color-accent` | `#FF6B6B` | Section headings, borders, card accents |
| `--color-accent-light` | `#ff8585` | Light red hover (links on dark) |
| `--color-primary` | `#5271ff` | Nav CTA, links, featured borders |
| `--color-primary-hover` | `#4560e6` | Blue hover |
| `--color-primary-dark` | `#1e3a8a` | Talk titles, headings on light |
| `--color-blue-section` | `rgb(73, 80, 251)` | Blue section background (always with noise) |
| `--color-blue-royal` | `#4169E1` | Company names, MC badge |
| `--color-bg-dark` | `#000000` | Hero, footer |
| `--color-bg-light` | `#f9f9f9` | Alternating light sections |
| `--color-bg-lighter` | `#f8fafc` | Schedule headers, break cards |
| `--color-text-heading` / `-primary` / `-secondary` / `-muted` | `#222` / `#333` / `#555` / `#888` | Text ramp on light |
| `--color-border` / `--color-divider` | `#e2e8f0` / `#eaeaea` | Card borders, dividers |

Blue sections always use the `.section-blue-noise` class (blue + `noise-light.png` tiled). Never a flat blue block.

### Stage palette (dark editorial)

| Token | Value | Usage |
|-------|-------|-------|
| `--color-stage-bg` | `#000000` | Page background |
| `--color-surface-1` | `#181818` | Cards, tiles, showreel frame |
| `--color-surface-2` | `#1F1F1F` | Featured card, card hover, final CTA panel |
| `--color-surface-3` | `#272727` | Highest elevation, avatar placeholders |
| `--color-line` / `--color-line-soft` | `#272727` / `#1F1F1F` | 1px borders, dividers |
| `--color-ink` | `#F5F5F3` | Primary text (warm off-white, never pure `#fff` for body) |
| `--color-ink-soft` | `#B8B6AF` | Body copy, leads, nav links |
| `--color-ink-mute` | `#86847D` | Meta, captions, footer |
| `--color-red` | `#ff5252` | The only accent: CTA, kicker, dots, icons, featured border |
| `--color-red-hover` | `#ff3838` | CTA hover |
| `--color-red-soft` | `#ff8585` | Text links hover, `::selection` text |
| `--color-red-dim` | `rgba(255,82,82,0.14)` | Icon tiles, step numbers, dot halos, selection bg |
| `--color-on-red` | `#0C0C0A` | Text on red fills |

Stage borders on hover tint red: `rgba(255,82,82,0.35)`; featured tier `rgba(255,82,82,0.45)`. White-alpha borders (`rgba(255,255,255,0.07-0.14)`) are for glass elements (nav, chips, ghost buttons).

### Contrast rules (important)

- **White on `#ff5252` is ~3.2:1 and fails WCAG AA** for normal text. In Stage, text on red fills uses `--color-on-red` (`#0C0C0A`, ~6:1). In Classic the existing white-on-red CTA is tolerated because it is bold uppercase with a glow, but for any new red surface carrying text, use dark ink.
- White on `#5271ff` is ~4.1:1: fine for bold 18px+/buttons, not for small body text. Use `--color-primary-dark` for blue text on white.
- `#ff5252` on black is ~6.6:1: safe for red text on dark backgrounds.
- Keep `--color-ink-mute` for ≥12px meta text only, never for paragraphs.

## Typography

Poppins everywhere. Use `text-wrap: balance` on headings and `text-wrap: pretty` on leads.

| Role | Classic | Stage (desktop → ≤620px) |
|------|---------|--------------------------|
| Display / hero title | `4rem` 700 red | `60px`/`1.04` 700, `-0.035em`, gradient text → `36px`/`40px` |
| Tagline statement | - | `48px`/`1.12` 600, `-0.03em` → `30px`/`36px` |
| Section h2 | `2.5rem` | `36px`/`40px` 700, `-0.03em` → `30px`/`36px` |
| Card h3 | `1.15-1.5rem` | `20px`/`28px` 600, `-0.01em` |
| Lead | `1.5rem` hero text | `18-20px`/`28px` 400, `--color-ink-soft` |
| Body | `1rem` | `16px`/`24px` |
| Kicker / eyebrow | uppercase subtitle `letter-spacing: 2px` | `14px` 600 red, `0.02em` |
| Meta / caption | `0.9rem` | `12-14px`, `--color-ink-mute`; uppercase + `0.04em` only for tiny labels |
| Stat number | - | `36px`/`40px` 700, `-0.03em`, key figure in red |
| Price | `2.5rem` | `48px`/`1` 700 (4-up grid: `36px`) |

Stage display gradient: `linear-gradient(100deg, #FFFFFF, #9B9B9B)` clipped to text. Reserve it for the hero h1 and the final CTA h2.

## Spacing, radius, layout

Stage uses a 4/8-based scale (Classic uses ad-hoc `rem` values; reuse these tokens when adding new Classic code too):

`--space-25` 2px · `--space-50` 4px · `--space-75` 8px · `--space-100` 12px · `--space-200` 16px · `--space-300` 24px · `--space-400` 32px · `--space-500` 40px · `--space-600` 48px · `--space-700` 64px · `--space-800` 80px · `--space-900` 96px

Radius: `--radius-sm` 8px (Classic buttons) · `--radius-md` 12px (Classic cards, icon tiles) · `--radius-lg` 16px (stat tiles, video screen) · `--radius-xl` 24px (Stage cards) · `--radius-2xl` 32px (pricing tiers, final CTA) · `--radius-full` (pills: buttons, nav, chips).

Layout: Classic container `1200px` with `1rem` gutter; Stage container `1120px` with `24px` gutter; reading measure `680px` (`--measure`). Section rhythm: Classic `4rem` vertical padding; Stage `96px` (→ `64px` on mobile), section head margin `48px`.

Breakpoints: Classic `992px` / **`768px`** (main) / `640px`. Stage `900px` (nav collapses, grids halve) / `620px` (single column, mobile type).

## Elevation and texture

- **Classic**: white cards with soft shadows (`0 5px 15px rgba(0,0,0,0.08)` → hover `0 10px 25px rgba(0,0,0,0.12)`) and `translateY(-4px/-5px)` lift. Primary CTA glows red: `box-shadow: 0 0 20px rgba(255,82,82,0.3)`.
- **Stage**: no drop shadows on cards. Elevation = lighter surface + 1px line. Hover = `translateY(-4px)` + red-tinted border + next surface step. Atmosphere comes from a **radial red glow** behind hero/final CTA (`radial-gradient(ellipse, rgba(255,82,82,0.08), transparent 62%)`, blurred), and optional film grain (`noise-light.png` at ~4% opacity with `mix-blend-mode: screen`). The 2027 site adds ambient decor layers behind sections: dot grid, red conic **beams** (faisceaux) hanging from the top at ±22°, side glows, a top band and thin concentric rings. Recipes, placement and rules: `references/components.md` §12.
- Glass is reserved for floating chrome: nav pill (`rgba(18,18,18,0.62)` + `backdrop-filter: blur(18px) saturate(140%)`), video overlays, mobile menu.

## Motion

- Easing: `--ease-out: cubic-bezier(0.22, 1, 0.36, 1)` for everything in Stage. Classic uses `0.3s ease`.
- Durations: `.3s` micro (color, buttons), `.5s` cards and accordions, `.7-.8s` reveals.
- Hover: lift `translateY(-2px)` (buttons) or `-4px` (cards); press `scale(0.98)`; arrow icons slide `translateX(4px)`.
- Scroll reveal: fade + `translateY(32px)` once, via IntersectionObserver; hero content animates on load with 60ms staggers so it never depends on JS.
- Signature moves: word-by-word "lighting up" of a tagline sentence (muted → ink, 55ms per word); pulsing red live-dot; red progress bar on media.
- **Always** honour `prefers-reduced-motion`: drop transforms, keep short opacity fades, disable smooth scroll and loops. Pause any canvas/video loop off-screen and offer a pause button.

Scripts and CSS for each: `references/motion.md`.

## Components at a glance

Details and copy-paste CSS/Astro in `references/components.md`.

- **Buttons**. Classic: `8px` radius, uppercase, bold, emoji prefix (`🎟️ Get Tickets`), red primary with glow, white-outline secondary. Stage: pill, sentence case, 600 weight, `14px 24px` padding, red primary with dark ink + optional trailing arrow SVG; ghost = transparent + `rgba(255,255,255,0.14)` border.
- **Nav**. Classic: logo + date/location + links + blue newsletter CTA. Stage: floating glass pill, centered, max 980px, wordmark + year, links as pills, red CTA, full-screen blurred mobile menu with staggered links.
- **Hero**. Classic: full-viewport black, red "TechReady", tagline, red date, CTA row (phase-dependent, see the website repo `AGENTS.md`). Stage: eyebrow chip with red dot (`date · venue, city`), gradient h1 stating the promise, lead with bold key numbers, CTA row, small note (early bird), showreel frame, 4 stat tiles.
- **Section head** (Stage): kicker (red) → h2 → lead. Every content section uses it.
- **Cards**: benefit card with 44px red-dim icon tile; numbered step cards; speaker card (square photo, name 600, role muted; Classic adds company in royal blue and the MC ribbon); round-table replay card (kicker, title, "Watch the replay →").
- **Pricing / sponsoring tiers**: featured tier gets red border, `surface-2` and a red pill tag; check-mark list in red; full-width button. Tiers: Platinum, Gold, Party/After, Digital (prices change per edition: read them from the repo content, never invent).
- **Partners strip**: muted uppercase caption + logo row at 80% opacity.
- **FAQ**: borderless rows, `+` icon rotates 45° and turns red when open, `max-height` transition, `aria-expanded`.
- **Final CTA panel**: `surface-2`, `radius-2xl`, glow, gradient h2, CTA row.
- **Footer**: brand blurb, link columns with tiny uppercase headings, legal row; links: Legal Mentions, Code of Conduct, Kit Media, Newsletter, contact form, LinkedIn, Bluesky.

## Share visuals (OG, social, JSON-LD)

Stage share visuals follow the 2027 renders (`assets/og-stage-2027-*.jpg`). Full spec in `references/share-visuals.md`.

- **Backdrop**: black with one large red halo off-centre up right (`rgba(255,82,82,0.29)` at its peak, centre `78% 42%` on 1200×630, `78% 22%` on 1080×1080) and a faint red glow in the bottom-left corner. No beams, dots, rings or grain: they turn to mush in a small preview.
- **Layout**, left-aligned on a 72px margin: kicker chip with red dot ("La conférence Cloud & IA") → wordmark "TechReady" 700 red + "2027" in Poppins 300 off-white → `IA • CLOUD • INNOVATION` tracked uppercase → date with day and month in red, year in ink → "Nantes • France" in ink-soft → red "techready.live" pill bottom right with dark ink.
- **Formats**: 1200×630 for `og:image` / `twitter:image`, 1080×1080 for social posts and the JSON-LD `image` array. JPEG under 100 KB, exported from 2x masters. Each new design gets a new file name (the site caches images for a year).
- One render per language. No emoji, prices, capacity or CTA buttons on a preview.

## Iconography and imagery

- Icons: inline SVG, stroke-based (`stroke-width` 1.8 in tiles, 2.2-2.4 for arrows/checks), `currentColor`, round caps/joins. Size 18-22px. No icon fonts.
- Emoji are a Classic-only convention in CTA labels and the hero date. Do not use emoji in Stage UI.
- Speaker photos: square PNG `1:1`, `object-fit: cover`. Placeholder in Stage: initials on `surface-3`, 36px 700 muted.
- Partner logos: transparent PNG; on Stage dark backgrounds, use the light/monochrome variant or render the name as text in `--color-ink-soft`.
- Photography/video: dark, stage-lit, warm light beams (`rgb(255,238,220)`) with red accents; vignette. No stock-photo handshakes.
- YouTube embeds via `youtube-nocookie.com`.

## Voice and copy

- Concrete over hype: lead with the facts people decide on (date, venue, number of attendees/speakers, price). "500 participants, 30 speakers" beats "an unforgettable experience".
- Speak about **round tables** where tech leaders share what worked, what did not, and their doubts. Disagreement is a feature.
- Short sentences, active voice, "you"/"vous". No exclamation marks in headings.
- Site language is English; French is used for French-audience materials and many talks. Keep French typography (non-breaking space before `? ! : ;`, `€` after the number with a narrow no-break space: `60 € TTC`).
- CTAs say the outcome: "Get Tickets" / "Réserver ma place", "Become a Partner" / "Devenir partenaire", "Watch the replay" / "Regarder le replay".
- Always track key links with `data-umami-event="<Label>"` on the website.

## Accessibility checklist

- Skip link to `#main`; visible `:focus-visible` ring (`2px solid` red, `3px` offset).
- Text on red uses dark ink (Stage). Check any new pairing against WCAG AA.
- Buttons are `<a>` for navigation and `<button>` for actions; toggles carry `aria-expanded`/`aria-controls`; decorative SVGs get `aria-hidden="true"`; canvas gets `role="img"` + description.
- Mobile menu closes on `Escape` and on link click, and locks body scroll while open.
- Reduced motion respected everywhere.

## Do / Don't

- Do use CSS variables for every color (`var(--color-*)`); the only inline exceptions are `rgba()` for shadows/alpha and SVG attributes.
- Do keep one red primary CTA per view; everything else is secondary/ghost.
- Don't introduce gradients other than the display text gradient, the red glow, the Stage decor layers (`components.md` §12) and the share-visual halo (`share-visuals.md`).
- Don't put the blue palette in Stage, or the warm-grey ink ramp in Classic.
- Don't use SVG for OG images, favicons or JSON-LD.
- Don't hardcode event facts from memory: read them from the repo (`src/content`, `public/conference.json`) or the TechReady MCP `event-info` tool.
