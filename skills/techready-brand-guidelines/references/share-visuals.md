# Share visuals (Stage): OG, social posts, JSON-LD

Reference renders: `assets/og-stage-2027-1200x630.jpg` (link previews) and `assets/og-stage-2027-1080x1080.jpg` (feeds, JSON-LD 1:1). Measures below are at 1x. Designers export at 2x (2400×1260, 2160×2160), then the site downscales.

## 1. Backdrop: the "stage halo"

Black base, one large red halo placed off-centre (up right), and a faint red glow in the bottom-left corner. No dots, beams, rings or grain in share visuals: the text has to stay readable once shrunk to a 500px preview.

| Layer | Wide 1200×630 | Square 1080×1080 |
|-------|---------------|------------------|
| Base | `#000000` | `#000000` |
| Halo centre | `78% 42%` | `78% 22%` |
| Halo peak | `rgba(255,82,82,0.29)` (reads `#4a1818`) | same |
| Halo radius (to transparent) | ~38% of the width | ~45% of the width |
| Corner glow | bottom-left, `rgba(255,82,82,0.08)` (`#150707`) fading in ~25% of the width | bottom-left, `rgba(255,82,82,0.10)` |

Falloff measured on the wide render, from the halo centre (2x pixels): 0 → 0.29, 200 → 0.22, 400 → 0.17, 700 → 0.055, ~900 → 0. It is a soft, almost linear fade, not a hot spot.

CSS (same values work in an SVG or HTML template rendered to PNG):

```css
.share-backdrop {
  background:
    radial-gradient(
      circle 38vw at 78% 42%,
      rgba(255, 82, 82, 0.29),
      rgba(255, 82, 82, 0.17) 45%,
      rgba(255, 82, 82, 0.055) 78%,
      transparent
    ),
    radial-gradient(circle 26vw at 0% 100%, rgba(255, 82, 82, 0.08), transparent),
    #000;
}
```

For the square, move the halo to `78% 22%` and widen it to `circle 45vw`.

The halo is a share-visual backdrop. It is much stronger than the site's hero glow (`0.08` alpha, see `components.md` §3 and the ambient decor in §12). Do not put it on the website without asking: the 2027 site keeps its own hero decor.

## 2. Layout

Everything is left-aligned on a 72px side margin, in both formats. Top and bottom margins are 56px (wide) and 80px (square).

Wide 1200×630, top to bottom:

| Element | Spec |
|---------|------|
| Kicker chip | Pill at `72,56`, 44px tall, fill `#0b0b0b`, 1px border `#2d2d2d`. Red dot 12px (`#ff5252`) with a `#371818` halo ring. Text "La conférence Cloud & IA", Poppins 500 ~18px, `--color-ink-soft` |
| Wordmark | "TechReady" Poppins 700 ~128px, `#ff5252`, tracking `-0.03em`. Then "2027" on the same baseline, same size, Poppins **300**, `#e2dedd`. Cap top at y≈212 |
| Tagline | `IA • CLOUD • INNOVATION` (EN: `AI • CLOUD • INNOVATION`), Poppins 600 ~27px, uppercase, tracking ~0.2em, `--color-ink` `#f5f5f3`, 28px below the wordmark descender |
| Date | "10 juin" Poppins 700 ~62px `#ff5252`, then "2027" same size in `--color-ink`. Cap top at y≈478 |
| Place | "Nantes • France", Poppins 400 ~24px, `--color-ink-soft` `#b8b6af` |
| Domain pill | Bottom right, right and bottom margins 72/56px, 58px tall, ~200px wide, fill `#ff5252`, text "techready.live" Poppins 600 ~22px in `--color-on-red` |

Square 1080×1080: same elements, the wordmark stacks ("TechReady" on one line, "2027" light on the next), the date drops the year ("10 juin", the wordmark already carries it), and the tagline sits under "2027". Kicker top-left, date + place bottom-left, domain pill bottom-right.

Rules:
- Two weights carry the wordmark: 700 red for the brand, 300 off-white for the year. Do not set the year in red.
- Red appears on the wordmark, the date (day and month), the kicker dot and the domain pill only.
- Text on the red pill uses dark ink (`#0C0C0A`), never white.
- No emoji, no buttons ("Get tickets") and no capacity or price: a preview is not a CTA and those facts change.
- The text stays inside the central safe area: LinkedIn and X crop 1.91:1 to about 2:1, and WhatsApp shows a square thumbnail of the left side.
- One visual per language. The FR render says "10 juin" and "La conférence Cloud & IA". An EN render says "10 June" and "The Cloud & AI conference".

## 3. Export and wiring on the website

- Formats: 1200×630 (Open Graph, Twitter `summary_large_image`) and 1080×1080 (social posts, JSON-LD). JPEG, mozjpeg quality ~86, 4:4:4 chroma so the red edges stay clean. Target < 100 KB each (WhatsApp drops previews above ~300 KB).
- Never SVG for OG, favicons or JSON-LD.
- Name files by edition and size (`techready-2027-1200x630.jpg`) under `public/images/og/`. The site serves images with a one-year `immutable` cache, and LinkedIn or Slack cache previews: a new design gets a new file name.
- In the 2027 repo, the URLs live in `site.images` (`src/data/edition.ts`). `npm run og -- <wide@2x.png> <square@2x.png>` exports them. `SEOHead.astro` uses the wide one for `og:image` / `twitter:image` with `og:image:type`, width, height and a localised alt. `schema.ts` gives `Event` and `EventSeries` both formats as an `image` array, as Google asks for several aspect ratios on events.
- Alt text describes what the image says: "TechReady 2027, la conférence Cloud et IA, le 10 juin 2027 à Nantes".
- After deploy, refresh previews with the LinkedIn Post Inspector and the Facebook Sharing Debugger.
