// Placeholder product art, drawn as inline SVG so the dummy UI needs no image assets.
// Swap any of these for real <img> tags later without touching the layout.

let uid = 0;
const nextId = (p) => `${p}${++uid}`;

function svg(inner, cls = '') {
  return `<svg class="art ${cls}" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">${inner}</svg>`;
}

// Soft top-left light / bottom-right shadow laid over a garment silhouette.
function shaded(d, fill, extra = '') {
  const g = nextId('sh');
  const c = nextId('cl');
  return `
    <defs>
      <linearGradient id="${g}" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0" stop-color="#fff" stop-opacity=".2"/>
        <stop offset=".5" stop-color="#fff" stop-opacity="0"/>
        <stop offset="1" stop-color="#000" stop-opacity=".25"/>
      </linearGradient>
      <clipPath id="${c}"><path d="${d}"/></clipPath>
    </defs>
    <path d="${d}" fill="${fill}"/>
    <g clip-path="url(#${c})">${extra}</g>
    <path d="${d}" fill="url(#${g})"/>`;
}

const TEE = 'M36 10 Q50 19 64 10 L90 22 L98 46 L82 52 L78 40 L78 93 Q50 96 22 93 L22 40 L18 52 L2 46 L10 22 Z';
const SHIRT_SS = 'M38 8 L50 14 L62 8 L88 20 L97 46 L82 52 L78 40 L78 94 L22 94 L22 40 L18 52 L3 46 L12 20 Z';
const SHIRT_LS = 'M38 8 L50 14 L62 8 L82 16 L97 82 L86 86 L76 42 L77 94 L23 94 L24 42 L14 86 L3 82 L18 16 Z';

function collar(color) {
  return `
    <path d="M38 8 L50 14 L44 25 L33 13 Z" fill="${color}"/>
    <path d="M62 8 L50 14 L56 25 L67 13 Z" fill="${color}"/>`;
}

function buttons(from, to, color = 'rgba(0,0,0,.35)') {
  let out = `<line x1="50" y1="${from - 8}" x2="50" y2="${to + 8}" stroke="rgba(0,0,0,.18)" stroke-width=".8"/>`;
  for (let y = from; y <= to; y += 14) out += `<circle cx="50" cy="${y}" r="1.1" fill="${color}"/>`;
  return out;
}

export function tee({ color = '#a8616a', sleeves, neck, mark, stripes } = {}) {
  let extra = '';
  if (sleeves) {
    extra += `<path d="M36 10 L10 22 L2 46 L18 52 L22 40 L27 22 Z" fill="${sleeves}"/>
              <path d="M64 10 L90 22 L98 46 L82 52 L78 40 L73 22 Z" fill="${sleeves}"/>`;
  }
  if (stripes) {
    extra += `<path d="M22 93 Q30 60 40 36" fill="none" stroke="${stripes}" stroke-width="3"/>
              <path d="M78 93 Q70 60 60 36" fill="none" stroke="${stripes}" stroke-width="3"/>`;
  }
  if (mark) extra += `<rect x="43" y="34" width="14" height="10" rx="2" fill="${mark}"/>`;
  return svg(
    shaded(TEE, color, extra) +
      `<path d="M36 10 Q50 19 64 10" fill="none" stroke="${neck || 'rgba(0,0,0,.22)'}" stroke-width="2.4"/>`
  );
}

export function polo({ color = '#24352f' } = {}) {
  return svg(
    shaded(TEE, color) +
      `<path d="M36 10 L50 20 L45 29 L33 14 Z" fill="${color}" stroke="rgba(255,255,255,.12)" stroke-width=".6"/>
       <path d="M64 10 L50 20 L55 29 L67 14 Z" fill="${color}" stroke="rgba(255,255,255,.12)" stroke-width=".6"/>
       <line x1="50" y1="20" x2="50" y2="38" stroke="rgba(0,0,0,.3)" stroke-width=".8"/>`
  );
}

export function shirt({ color = '#b08a3e', long = false, pattern, pockets, collarColor } = {}) {
  const d = long ? SHIRT_LS : SHIRT_SS;
  let extra = '';
  if (pattern === 'diamond') {
    const p = nextId('pt');
    extra += `<defs><pattern id="${p}" width="7" height="9" patternUnits="userSpaceOnUse">
        <path d="M3.5 0 L7 4.5 L3.5 9 L0 4.5 Z" fill="rgba(90,60,20,.42)"/></pattern></defs>
      <rect width="100" height="100" fill="url(#${p})"/>`;
  }
  if (pattern === 'stripe') {
    const p = nextId('pt');
    extra += `<defs><pattern id="${p}" width="4" height="4" patternUnits="userSpaceOnUse">
        <rect width="1.6" height="4" fill="rgba(170,60,90,.55)"/></pattern></defs>
      <rect width="100" height="100" fill="url(#${p})"/>`;
  }
  if (pockets) {
    extra += `<rect x="29" y="32" width="14" height="14" rx="1" fill="rgba(0,0,0,.09)"/>
              <rect x="57" y="32" width="14" height="14" rx="1" fill="rgba(0,0,0,.09)"/>`;
  }
  return svg(shaded(d, color, extra) + collar(collarColor || color) + buttons(28, 84));
}

export function trousers({ color = '#cbb9a3', wide = 1 } = {}) {
  const o = 26 - 4 * wide;
  const d = `M31 5 L69 5 L${100 - o} 96 L54 96 L50 32 L46 96 L${o} 96 Z`;
  return svg(
    shaded(d, color) +
      `<path d="M31 5 L69 5 L69.4 11 L30.6 11 Z" fill="rgba(0,0,0,.14)"/>
       <line x1="50" y1="11" x2="50" y2="30" stroke="rgba(0,0,0,.22)" stroke-width=".8"/>`
  );
}

export function cap({ color = '#16161a', brim, panel, mark } = {}) {
  const dome = 'M20 60 C15 30 33 17 50 17 C67 17 85 30 80 60 C68 53 32 53 20 60 Z';
  const visor = 'M16 60 C34 51 66 51 84 60 C91 70 86 80 77 79 C60 69 40 69 23 79 C14 80 9 70 16 60 Z';
  let extra = '';
  if (panel) extra += `<path d="M34 58 C32 36 40 20 50 17 C60 20 68 36 66 58 Z" fill="${panel}"/>`;
  if (mark) extra += `<rect x="43" y="34" width="14" height="12" rx="3" fill="${mark}"/>`;
  return svg(
    `<g transform="translate(50 50) scale(1.28) translate(-50 -48)">${
      shaded(dome, color, extra) +
      shaded(visor, brim || color) +
      `<circle cx="50" cy="17" r="2.4" fill="${brim || color}"/>`
    }</g>`
  );
}

export function bottle({ glass = '#9fc0de', top = '#c9ccd2', shape = 'square', label = true } = {}) {
  const g = nextId('gl');
  const rx = shape === 'flask' ? 22 : shape === 'slim' ? 4 : 6;
  const x = shape === 'slim' ? 30 : 17;
  const w = 100 - x * 2;
  return svg(`
    <defs><linearGradient id="${g}" x1="0" x2="1">
      <stop offset="0" stop-color="#fff" stop-opacity=".55"/>
      <stop offset=".35" stop-color="#fff" stop-opacity=".05"/>
      <stop offset="1" stop-color="#000" stop-opacity=".2"/>
    </linearGradient></defs>
    <rect x="38" y="5" width="24" height="22" rx="2" fill="${top}"/>
    <rect x="38" y="5" width="24" height="22" rx="2" fill="url(#${g})"/>
    <rect x="44" y="27" width="12" height="6" fill="rgba(0,0,0,.25)"/>
    <rect x="${x}" y="33" width="${w}" height="61" rx="${rx}" fill="${glass}"/>
    <rect x="${x}" y="33" width="${w}" height="61" rx="${rx}" fill="url(#${g})"/>
    ${label ? `<rect x="40" y="56" width="20" height="2" fill="rgba(0,0,0,.35)"/>
               <rect x="43" y="62" width="14" height="1.4" fill="rgba(0,0,0,.25)"/>` : ''}`);
}

const SOCK = 'M38 6 L62 6 L62 54 Q62 63 69 67 L85 77 Q95 85 87 93 Q80 98 70 93 L44 79 Q38 75 38 67 Z';

export function sock({ color = '#c62828', cuff = '#111', toe } = {}) {
  return svg(
    shaded(
      SOCK,
      color,
      `<rect x="36" y="6" width="28" height="12" fill="${cuff}"/>
       ${toe ? `<circle cx="84" cy="88" r="11" fill="${toe}"/>` : ''}`
    )
  );
}

// Reward bubble contents
export function sockTrio() {
  const one = (color, cuff, rot, tx, ty) =>
    `<g transform="translate(${tx} ${ty}) rotate(${rot} 50 50) scale(.78)">${shaded(
      SOCK,
      color,
      `<rect x="36" y="6" width="28" height="12" fill="${cuff}"/>`
    )}</g>`;
  return svg(
    `<g transform="rotate(-34 50 50)">${one('#14161c', '#0c0d11', 22, 22, 0) + one('#bfc3c8', '#d5d8dc', 10, 11, 5) + one('#1d3261', '#1d3261', -6, -2, 12)}</g>`,
    'art-plain'
  );
}

export function hamper() {
  return svg(
    `<path d="M26 44 Q50 76 74 44 Z" fill="rgba(255,255,255,.16)" stroke="rgba(255,255,255,.5)" stroke-width="1.2"/>
     <line x1="50" y1="62" x2="44" y2="88" stroke="rgba(255,255,255,.55)" stroke-width="1.6"/>
     <ellipse cx="43" cy="90" rx="13" ry="3" fill="rgba(255,255,255,.3)"/>
     <circle cx="40" cy="40" r="8" fill="#4a2a1c"/>
     <circle cx="54" cy="36" r="8" fill="#6b3d22"/>
     <circle cx="62" cy="44" r="7" fill="#3a2016"/>
     <circle cx="47" cy="27" r="7" fill="#8a9a3a"/>
     <circle cx="57" cy="25" r="5" fill="#b5651d"/>`,
    'art-plain'
  );
}

// Small generic brand marks (not real logos)
export const marks = {
  a: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M8 3 L10.5 9 M16 3 L13.5 9 M7 10 Q12 7 17 10 L15 17 Q12 20 9 17 Z" fill="none" stroke="currentColor" stroke-width="1.1" stroke-linejoin="round"/></svg>`,
  b: `<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="2" y="8" width="20" height="3" fill="currentColor"/><rect x="4" y="13" width="16" height="3" fill="currentColor"/></svg>`,
  c: `<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="currentColor"/></svg>`,
  d: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2 L22 12 L12 22 L2 12 Z" fill="none" stroke="currentColor" stroke-width="1.6"/></svg>`,
};

export const icons = {
  home: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 3.2 3.5 10.4V20a1 1 0 0 0 1 1h5v-6h5v6h5a1 1 0 0 0 1-1v-9.6Z" fill="currentColor"/></svg>`,
  close: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6 6 18" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>`,
  back: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M14.5 5.5 8 12l6.5 6.5" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  play: `<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9.2" fill="none" stroke="currentColor" stroke-width="1.5"/><path d="M10 8.3v7.4l6-3.7Z" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/></svg>`,
  lock: `<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="4.5" y="9.5" width="15" height="11" rx="1.5" fill="none" stroke="currentColor" stroke-width="1.3"/><path d="M8 9.5V7a4 4 0 0 1 8 0v2.5" fill="none" stroke="currentColor" stroke-width="1.3"/><circle cx="12" cy="15" r="1.1" fill="currentColor"/></svg>`,
};
