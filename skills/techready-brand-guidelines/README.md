# techready-brand-guidelines

Palette, typographie, composants, motion et tokens de la marque TechReady (conférence organisée par TechTown à Nantes).

Deux modes :
- **Classic** : le site techready.live 2026 (hero noir, wordmark rouge, sections bleues texturées).
- **Stage** : direction « dark editorial » proposée pour 2027 (surfaces sombres, rouge seul accent, boutons pill, glow, reveals).

| Fichier | Usage |
|---------|-------|
| `SKILL.md` | Règles de marque, tokens, contraste, voix |
| `references/components.md` | Recettes CSS/HTML/Astro des composants |
| `references/motion.md` | Animations et scripts d'interaction |
| `references/share-visuals.md` | Visuels OG et réseaux sociaux : halo, mise en page, export, câblage SEO |
| `templates/style.css` | Variables CSS (Classic + Stage via `data-theme="stage"`) |
| `templates/theme.ts` | Tokens TypeScript |
| `assets/` | Logo SVG, logo PNG 512, OG Classic 2026 et OG Stage 2027 (1200x630, 1080x1080), texture noise |

Source des tokens : `src/layouts/Layout.astro` du repo `techready-2026-website`.
