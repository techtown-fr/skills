// TechReady Design Tokens — TypeScript (Classic + Stage)
export const fontFamily = "'Poppins', system-ui, sans-serif";

export const red = {
  base: '#ff5252',
  hover: '#ff3838',
  accent: '#FF6B6B',
  light: '#ff8585',
  dim: 'rgba(255, 82, 82, 0.14)',
  onRed: '#0C0C0A', // text on red fills (white is only ~3.2:1)
} as const;

export const classic = {
  primary: '#5271ff',
  primaryHover: '#4560e6',
  primaryDark: '#1e3a8a',
  blueSection: 'rgb(73, 80, 251)',
  blueRoyal: '#4169E1',
  bgDark: '#000000',
  bgLight: '#f9f9f9',
  bgLighter: '#f8fafc',
  textHeading: '#222',
  textPrimary: '#333',
  textSecondary: '#555',
  textMuted: '#888',
  border: '#e2e8f0',
  divider: '#eaeaea',
  linkedin: '#0072b1',
} as const;

export const stage = {
  bg: '#000000',
  surface1: '#181818',
  surface2: '#1F1F1F',
  surface3: '#272727',
  line: '#272727',
  lineSoft: '#1F1F1F',
  ink: '#F5F5F3',
  inkSoft: '#B8B6AF',
  inkMute: '#86847D',
  redLine: 'rgba(255, 82, 82, 0.35)',
  redLineStrong: 'rgba(255, 82, 82, 0.45)',
  glassBg: 'rgba(18, 18, 18, 0.62)',
  ghostLine: 'rgba(255, 255, 255, 0.14)',
  // Canvas / video lighting
  stageLight: 'rgb(255, 238, 220)',
} as const;

export const space = {
  25: '2px', 50: '4px', 75: '8px', 100: '12px', 200: '16px', 300: '24px',
  400: '32px', 500: '40px', 600: '48px', 700: '64px', 800: '80px', 900: '96px',
} as const;

export const radius = {
  sm: '8px', md: '12px', lg: '16px', xl: '24px', '2xl': '32px', full: '999px',
} as const;

export const typography = {
  fontFamily,
  weights: { light: 300, normal: 400, medium: 500, semibold: 600, bold: 700 },
  stage: {
    display: { size: '60px', lineHeight: '1.04', tracking: '-0.035em', weight: 700, mobile: '36px' },
    tagline: { size: '48px', lineHeight: '1.12', tracking: '-0.03em', weight: 600, mobile: '30px' },
    h2: { size: '36px', lineHeight: '40px', tracking: '-0.03em', weight: 700, mobile: '30px' },
    h3: { size: '20px', lineHeight: '28px', tracking: '-0.01em', weight: 600 },
    lead: { size: '18px', lineHeight: '28px', weight: 400 },
    body: { size: '16px', lineHeight: '24px', weight: 400 },
    kicker: { size: '14px', tracking: '0.02em', weight: 600 },
    caption: { size: '12px', lineHeight: '16px', weight: 500 },
  },
  classic: {
    hero: '4rem', heroMobile: '3rem', section: '2.5rem', mobileHeading: '2rem',
    sub: '1.5rem', base: '1rem', sm: '0.9rem', xs: '0.8rem',
  },
} as const;

export const motion = {
  easeOut: 'cubic-bezier(0.22, 1, 0.36, 1)',
  fast: '0.3s',
  base: '0.5s',
  slow: '0.7s',
  revealOffset: '32px',
  staggerMs: 60,
  wordStaggerMs: 55,
} as const;

export const breakpoints = {
  classic: { tablet: 992, main: 768, small: 640 },
  stage: { tablet: 900, mobile: 620 },
} as const;
