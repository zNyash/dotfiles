// Catppuccin userstyles, re-colored with the active shell's palette.
//
//   deno run -A build.ts update        fetch the styles in styles.txt (+ the
//                                      Catppuccin lib and CSS they import) into the cache
//   deno run -A build.ts [build]       compile them into extension/dist/
//
// Palette (first one found):
//   --palette FILE / $USERSTYLES_PALETTE   JSON written by the Noctalia template
//                                          (noctalia/templates/userstyles-palette.json)
//   --omarchy                              the current Omarchy theme's colors.toml
//   --stock                                Catppuccin's own colors (no re-color)
//
// The palette goes into one Catppuccin flavor slot (mocha when it's dark, latte
// when it's light) and every style is compiled with both its dark and its light
// flavor set to that slot, so a site looks the same whatever its own theme.
// Surfaces are Noctalia's roles as in docs/design-system.md (same colors as
// GTK and Luciole); the accent (mauve, every style's default accent) is the
// palette's primary color.
import less from "npm:less@4.9.1"; // same as Stylus and catppuccin/userstyles
import postcss from "npm:postcss@8.4.49";
import meta from "npm:usercss-meta@0.12.0";
import { parse as parseToml } from "jsr:@std/toml@1.0.11";

const here = new URL(".", import.meta.url).pathname;
const cacheDir = `${Deno.env.get("XDG_CACHE_HOME") ?? `${Deno.env.get("HOME")}/.cache`}/userstyles`;
const distDir = `${here}extension/dist`;
const RAW = "https://raw.githubusercontent.com/catppuccin/userstyles/main/styles";
const LIB_URL = "https://userstyles.catppuccin.com/lib/";
// Any Catppuccin lib module (std/v1.less, mediawiki/v1.less, the old lib.less).
const LIB_IMPORT = /@import\s+(?:url\()?["']https:\/\/userstyles\.catppuccin\.com\/lib\/([\w./-]+\.less)["']\)?\s*;/g;
const STD = "std/v1.less";
// lib.less is an old alias that only imports std/v1.less.
const libPath = (mod: string) => (mod === "lib.less" ? STD : mod);
const CSS_IMPORT = /@import\s+url\(\s*["']?(https?:[^"')]+)["']?\s*\)\s*;?/g;

function slugs(): string[] {
  return Deno.readTextFileSync(`${here}styles.txt`).split("\n")
    .map((l) => l.trim()).filter((l) => l && !l.startsWith("#"));
}

async function fetchText(url: string): Promise<string> {
  const r = await fetch(url);
  if (!r.ok) throw new Error(`${r.status} ${url}`);
  return await r.text();
}

const importFile = (url: string) =>
  `${cacheDir}/imports/${url.replace(/^https?:\/\//, "").replace(/[^a-zA-Z0-9.-]+/g, "_")}`;

// ---------------------------------------------------------------- update
async function update() {
  for (const d of ["src", "imports"]) Deno.mkdirSync(`${cacheDir}/${d}`, { recursive: true });
  const imports = new Set<string>();
  const libs = new Set<string>([STD]);
  let failed = 0;
  const list = slugs();
  await Promise.all(list.map(async (slug) => {
    try {
      const src = await fetchText(`${RAW}/${slug}/catppuccin.user.less`);
      Deno.writeTextFileSync(`${cacheDir}/src/${slug}.less`, src);
      for (const m of src.matchAll(CSS_IMPORT)) imports.add(m[1]);
      for (const m of src.matchAll(LIB_IMPORT)) libs.add(libPath(m[1]));
    } catch (e) {
      failed++;
      console.error(`update ${slug}: ${(e as Error).message}`);
    }
  }));
  for (const mod of libs) {
    Deno.mkdirSync(dirOf(`${cacheDir}/lib/${mod}`), { recursive: true });
    Deno.writeTextFileSync(`${cacheDir}/lib/${mod}`, await fetchText(LIB_URL + mod));
  }
  for (const url of imports) Deno.writeTextFileSync(importFile(url), await fetchText(url));
  console.log(`updated ${list.length - failed}/${list.length} styles, ${libs.size} lib modules, ${imports.size} CSS imports`);
}

// ---------------------------------------------------------------- color math
type Lch = [number, number, number];
const lin = (c: number) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
const gam = (c: number) => {
  c = Math.min(Math.max(c, 0), 1);
  return c <= 0.0031308 ? 12.92 * c : 1.055 * c ** (1 / 2.4) - 0.055;
};
function rgbOf(hex: string): [number, number, number] {
  const h = hex.replace("#", "");
  return [0, 2, 4].map((i) => parseInt(h.slice(i, i + 2), 16)) as [number, number, number];
}
function hexOf(rgb: number[]): string {
  return "#" + rgb.map((c) => Math.round(Math.min(Math.max(c, 0), 255)).toString(16).padStart(2, "0")).join("");
}
function toOklab(hex: string): [number, number, number] {
  const [r, g, b] = rgbOf(hex).map((c) => lin(c / 255));
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  ];
}
function fromOklab([L, a, b]: number[]): string {
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (L - 0.0894841775 * a - 1.2914855480 * b) ** 3;
  return hexOf([
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
  ].map((c) => gam(c) * 255));
}
function toOklch(hex: string): Lch {
  const [L, a, b] = toOklab(hex);
  return [L, Math.hypot(a, b), ((Math.atan2(b, a) * 180) / Math.PI + 360) % 360];
}
const fromOklch = ([L, C, H]: Lch) =>
  fromOklab([L, C * Math.cos((H * Math.PI) / 180), C * Math.sin((H * Math.PI) / 180)]);
/** a → b by t, in OKLab */
function mix(a: string, b: string, t: number): string {
  const [x, y] = [toOklab(a), toOklab(b)];
  return fromOklab(x.map((v, i) => v + (y[i] - v) * t));
}

// Lightness steps for the Omarchy profile, whose theme only gives a background
// (OKLCH lightness offsets, chroma proportional to lightness). On a light
// surface every step goes darker instead (Latte: base > mantle > crust > surface0).
function ladder(surface: string, dark: boolean): Record<string, string> {
  const steps: [string, number][] = dark
    ? [["crust", -5], ["mantle", -2.5], ["layer1", 4], ["layer2", 9], ["layer3", 15], ["layer4", 21], ["layer5", 27]]
    : [["mantle", -3], ["crust", -6], ["layer1", -10], ["layer2", -15], ["layer3", -21], ["layer4", -27], ["layer5", -33]];
  const [L, C, H] = toOklch(surface);
  const base = L * 100;
  const perL = base > 0 ? Math.min(C / base, 0.0022) : 0;
  const out: Record<string, string> = {};
  for (const [name, off] of steps) {
    const lp = Math.min(Math.max(base + off, 0), 100);
    out[name] = fromOklch([lp / 100, lp * perL, H]);
  }
  return out;
}

// ---------------------------------------------------------------- palettes
// Normalized input every palette source is turned into.
export interface Input {
  surface: string; text: string; subtext: string; primary: string;
  red: string; brightRed: string; orange?: string; yellow: string; green: string;
  cyan: string; brightCyan: string; blue: string; brightBlue: string; magenta: string; brightMagenta: string;
  // Noctalia's surface roles (docs/design-system.md); absent for the Omarchy
  // theme, which only has a background color.
  roles?: { lowest: string; low: string; container: string; high: string; highest: string; outlineVariant: string; outline: string };
}
const NAMES = ["rosewater", "flamingo", "pink", "mauve", "red", "maroon", "peach", "yellow", "green", "teal",
  "sky", "sapphire", "blue", "lavender", "text", "subtext1", "subtext0", "overlay2", "overlay1", "overlay0",
  "surface2", "surface1", "surface0", "base", "mantle", "crust"] as const;
type Palette = Record<(typeof NAMES)[number], string>;

function isDark(hex: string) {
  return toOklch(hex)[0] < 0.6;
}

// Catppuccin's own colors for a flavor, read from the lib (first map = colors).
function stockPalette(flavor: "mocha" | "latte"): Palette {
  const lib = Deno.readTextFileSync(`${cacheDir}/lib/${STD}`);
  const line = lib.match(new RegExp(`^\\s*@${flavor}:\\s*\\{(.*)\\};\\s*$`, "m"))?.[1] ?? "";
  const out: Record<string, string> = {};
  for (const m of line.matchAll(/@([a-z0-9]+):\s*(#[0-9a-fA-F]{6})/g)) out[m[1]] = m[2];
  return out as Palette;
}

const hueGap = (a: number, b: number) => ((b - a + 540) % 360) - 180; // signed, a → b

// A theme color fills a Catppuccin hue slot only when it really is that hue
// (wallpaper palettes have near-monochrome "terminal" colors: their green is
// the primary, their yellow a grey). Otherwise the slot keeps Catppuccin's
// color, turned up to 15° toward the primary so it still sits in the palette.
function hueSlot(candidate: string | undefined, stock: string, primaryHue: number): string {
  const [sL, sC, sH] = toOklch(stock);
  if (candidate) {
    const [, C, H] = toOklch(candidate);
    if (C >= 0.04 && Math.abs(hueGap(H, sH)) <= 40) return candidate;
  }
  const d = hueGap(sH, primaryHue);
  return fromOklch([sL, sC, sH + Math.sign(d) * Math.min(Math.abs(d) * 0.5, 15)]);
}

// Surfaces on the Noctalia profile: the design system's roles, so a site's
// sidebar (mantle) is the same color as Luciole's and GTK's sidebar.
function roleSurfaces(p: Input, r: NonNullable<Input["roles"]>) {
  return {
    base: p.surface, mantle: r.low, crust: r.lowest,
    surface0: r.container, surface1: r.high, surface2: r.highest,
    overlay0: r.outlineVariant, overlay1: r.outline,
    overlay2: mix(r.outline, p.subtext, 0.5), subtext0: mix(r.outline, p.subtext, 0.75),
  };
}

// Omarchy themes only give a background: surfaces are derived from it.
function derivedSurfaces(p: Input) {
  const l = ladder(p.surface, isDark(p.surface));
  return {
    base: p.surface, mantle: l.mantle, crust: l.crust,
    surface0: l.layer1, surface1: l.layer2, surface2: l.layer3,
    overlay0: l.layer4, overlay1: l.layer5,
    overlay2: mix(l.layer5, p.subtext, 0.35), subtext0: mix(l.layer5, p.subtext, 0.7),
  };
}

export function toCatppuccin(p: Input): Palette {
  const dark = isDark(p.surface);
  const stock = stockPalette(dark ? "mocha" : "latte");
  const ph = toOklch(p.primary)[2];
  const hue = (name: keyof Palette, c?: string) => hueSlot(c, stock[name], ph);
  return {
    ...(p.roles ? roleSurfaces(p, p.roles) : derivedSurfaces(p)),
    subtext1: p.subtext, text: p.text,
    mauve: p.primary, // every style's accent
    red: hue("red", p.red), maroon: hue("maroon", p.brightRed), peach: hue("peach", p.orange),
    yellow: hue("yellow", p.yellow), green: hue("green", p.green),
    teal: hue("teal", p.cyan), sky: hue("sky", p.brightCyan), sapphire: hue("sapphire"),
    blue: hue("blue", p.blue), lavender: hue("lavender", p.brightBlue),
    pink: hue("pink", p.brightMagenta), flamingo: hue("flamingo"), rosewater: hue("rosewater"),
  };
}

export function noctaliaInput(file: string): Input {
  const c = JSON.parse(Deno.readTextFileSync(file));
  return {
    surface: c.surface, text: c.on_surface, subtext: c.on_surface_variant, primary: c.primary,
    red: c.red, brightRed: c.bright_red, yellow: c.yellow, green: c.green,
    cyan: c.cyan, brightCyan: c.bright_cyan, blue: c.blue, brightBlue: c.bright_blue,
    magenta: c.magenta, brightMagenta: c.bright_magenta,
    roles: {
      lowest: c.surface_container_lowest, low: c.surface_container_low, container: c.surface_container,
      high: c.surface_container_high, highest: c.surface_container_highest,
      outlineVariant: c.outline_variant, outline: c.outline,
    },
  };
}

export function omarchyInput(): Input {
  const dir = `${Deno.env.get("HOME")}/.local/state/omarchy/current/theme`;
  // deno-lint-ignore no-explicit-any
  const c = parseToml(Deno.readTextFileSync(`${dir}/colors.toml`)) as any;
  return {
    surface: c.background, text: c.foreground, subtext: c.light_foreground ?? c.foreground,
    primary: c.accent, red: c.red, brightRed: c.bright_red ?? c.red, orange: c.orange,
    yellow: c.yellow, green: c.green, cyan: c.cyan, brightCyan: c.bright_cyan ?? c.cyan,
    blue: c.blue, brightBlue: c.bright_blue ?? c.blue, magenta: c.magenta,
    brightMagenta: c.bright_magenta ?? c.magenta,
  };
}

// ---------------------------------------------------------------- CSS filters
// Icons are recolored with `filter:` chains; the lib has one per color, so new
// colors need new chains. Solver from Barrett Sonntag's "hex to CSS filter"
// (SPSA), with a fixed seed so builds are reproducible.
function filterFor(hex: string): string {
  let seed = parseInt(hex.slice(1), 16) || 1;
  const rand = () => {
    seed = (seed + 0x6d2b79f5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  const target = rgbOf(hex);
  const tHsl = hsl(target);
  function hsl([r, g, b]: number[]) {
    r /= 255; g /= 255; b /= 255;
    const max = Math.max(r, g, b), min = Math.min(r, g, b);
    let h = 0, s = 0;
    const l = (max + min) / 2;
    if (max !== min) {
      const d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
      h = max === r ? (g - b) / d + (g < b ? 6 : 0) : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
      h /= 6;
    }
    return [h * 100, s * 100, l * 100];
  }
  function apply(f: number[]): number[] {
    let c = [0, 0, 0]; // brightness(0) saturate(100%)
    const clamp = (v: number) => Math.min(Math.max(v, 0), 255);
    const mul = (m: number[]) =>
      (c = [
        clamp(c[0] * m[0] + c[1] * m[1] + c[2] * m[2]),
        clamp(c[0] * m[3] + c[1] * m[4] + c[2] * m[5]),
        clamp(c[0] * m[6] + c[1] * m[7] + c[2] * m[8]),
      ]);
    const linear = (s: number, i = 0) => (c = c.map((v) => clamp(v * s + i * 255)));
    // invert
    const inv = f[0] / 100;
    c = c.map((v) => clamp((inv + (v / 255) * (1 - 2 * inv)) * 255));
    // sepia
    const sp = f[1] / 100;
    mul([0.393 + 0.607 * (1 - sp), 0.769 - 0.769 * (1 - sp), 0.189 - 0.189 * (1 - sp),
      0.349 - 0.349 * (1 - sp), 0.686 + 0.314 * (1 - sp), 0.168 - 0.168 * (1 - sp),
      0.272 - 0.272 * (1 - sp), 0.534 - 0.534 * (1 - sp), 0.131 + 0.869 * (1 - sp)]);
    // saturate
    const st = f[2] / 100;
    mul([0.213 + 0.787 * st, 0.715 - 0.715 * st, 0.072 - 0.072 * st,
      0.213 - 0.213 * st, 0.715 + 0.285 * st, 0.072 - 0.072 * st,
      0.213 - 0.213 * st, 0.715 - 0.715 * st, 0.072 + 0.928 * st]);
    // hue-rotate
    const a = (f[3] * 3.6 * Math.PI) / 180, sin = Math.sin(a), cos = Math.cos(a);
    mul([0.213 + cos * 0.787 - sin * 0.213, 0.715 - cos * 0.715 - sin * 0.715, 0.072 - cos * 0.072 + sin * 0.928,
      0.213 - cos * 0.213 + sin * 0.143, 0.715 + cos * 0.285 + sin * 0.14, 0.072 - cos * 0.072 - sin * 0.283,
      0.213 - cos * 0.213 - sin * 0.787, 0.715 - cos * 0.715 + sin * 0.715, 0.072 + cos * 0.928 + sin * 0.072]);
    linear(f[4] / 100); // brightness
    linear(f[5] / 100, -(0.5 * (f[5] / 100)) + 0.5); // contrast
    return c;
  }
  function loss(f: number[]) {
    const c = apply(f), h = hsl(c);
    return Math.abs(c[0] - target[0]) + Math.abs(c[1] - target[1]) + Math.abs(c[2] - target[2]) +
      Math.abs(h[0] - tHsl[0]) + Math.abs(h[1] - tHsl[1]) + Math.abs(h[2] - tHsl[2]);
  }
  function fix(v: number, i: number) {
    let max = 100;
    if (i === 2) max = 7500;
    else if (i === 4 || i === 5) max = 200;
    if (i === 3) {
      if (v > max) v %= max;
      else if (v < 0) v = max + (v % max);
    } else if (v < 0) v = 0;
    else if (v > max) v = max;
    return v;
  }
  function spsa(A: number, a: number[], c: number, values: number[], iters: number) {
    const alpha = 1, gamma = 0.16667;
    let best = values, bestLoss = Infinity;
    const deltas = new Array(6), hi = new Array(6), lo = new Array(6);
    for (let k = 0; k < iters; k++) {
      const ck = c / (k + 1) ** gamma;
      for (let i = 0; i < 6; i++) {
        deltas[i] = rand() > 0.5 ? 1 : -1;
        hi[i] = values[i] + ck * deltas[i];
        lo[i] = values[i] - ck * deltas[i];
      }
      const diff = loss(hi) - loss(lo);
      for (let i = 0; i < 6; i++) {
        const g = (diff / (2 * ck)) * deltas[i];
        const ak = a[i] / (A + k + 1) ** alpha;
        values[i] = fix(values[i] - ak * g, i);
      }
      const l = loss(values);
      if (l < bestLoss) { best = values.slice(); bestLoss = l; }
    }
    return { values: best, loss: bestLoss };
  }
  let best = { values: [0, 0, 0, 0, 0, 0], loss: Infinity };
  for (let t = 0; t < 12 && best.loss > 1; t++) {
    let wide = { values: [50, 20, 3750, 50, 100, 100], loss: Infinity };
    for (let i = 0; wide.loss > 25 && i < 3; i++) {
      const r = spsa(5, [60, 180, 18000, 600, 1.2, 1.2], 15, [50, 20, 3750, 50, 100, 100], 1000);
      if (r.loss < wide.loss) wide = r;
    }
    const A = wide.loss, c = A + 1;
    const narrow = spsa(A, [0.25 * c, 0.25 * c, c, 0.25 * c, 0.2 * c, 0.2 * c], 2, wide.values.slice(), 500);
    if (narrow.loss < best.loss) best = narrow;
  }
  const [i, s, sa, h, b, ct] = best.values.map(Math.round);
  return `brightness(0) saturate(100%) invert(${i}%) sepia(${s}%) saturate(${sa}%) hue-rotate(${Math.round(h * 3.6)}deg) brightness(${b}%) contrast(${ct}%)`;
}

// ---------------------------------------------------------------- lib
function localLib(slot: "mocha" | "latte" | null, pal: Palette | null): string {
  let lib = Deno.readTextFileSync(`${cacheDir}/lib/${STD}`);
  if (!slot || !pal) return lib;
  const colors = NAMES.map((n) => `@${n}: ${pal[n]};`).join(" ");
  const filters = NAMES.map((n) => `@${n}: ${filterFor(pal[n])};`).join(" ");
  // The two maps hold one line per flavor; the first @<slot> line is the color
  // map, the second the filter map.
  let seen = 0;
  lib = lib.replace(new RegExp(`^(\\s*@${slot}:\\s*)\\{.*\\};\\s*$`, "gm"), (_m, pre) =>
    seen++ === 0 ? `${pre}{ ${colors} };` : `${pre}{ ${filters} };`);
  if (seen !== 2) throw new Error(`lib layout changed: found ${seen} @${slot} lines (expected 2)`);
  return lib;
}

const dirOf = (p: string) => p.slice(0, p.lastIndexOf("/"));

function* walkLess(dir: string): Generator<string> {
  for (const e of Deno.readDirSync(dir)) {
    if (e.isDirectory) yield* walkLess(`${dir}/${e.name}`);
    else if (e.name.endsWith(".less")) yield `${dir}/${e.name}`;
  }
}

// ---------------------------------------------------------------- compile
type Match = [string, string];
interface Section { m: Match[]; css: string }

// Matcher argument as Stylus reads it (pre-less.js): quoted strings only get
// `\\` turned into `\`, so regexps keep their escapes.
function cssString(s: string): string {
  s = s.trim();
  if (s[0] === '"' || s[0] === "'") return s.slice(1, -1).replace(/\\\\/g, "\\");
  return s;
}

function parseMatches(params: string): Match[] {
  const out: Match[] = [];
  const re = /(url-prefix|url|domain|regexp)\(\s*("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|[^)]*)\s*\)/g;
  for (const m of params.matchAll(re)) out.push([m[1], cssString(m[2])]);
  return out;
}

// CSS @imports (highlighting themes etc.) are inlined: the extension injects
// plain CSS, and a page's CSP could block the fetch. Some URLs are built from
// the flavor, so anything not fetched by `update` is fetched here and cached.
async function importText(url: string): Promise<string> {
  try {
    return Deno.readTextFileSync(importFile(url));
  } catch {
    const text = await fetchText(url);
    Deno.mkdirSync(`${cacheDir}/imports`, { recursive: true });
    Deno.writeTextFileSync(importFile(url), text);
    return text;
  }
}

// deno-lint-ignore no-explicit-any
async function inlineImports(root: any): Promise<void> {
  // deno-lint-ignore no-explicit-any
  const found: any[] = [];
  root.walkAtRules("import", (r: unknown) => void found.push(r));
  for (const rule of found) {
    const m = rule.params.match(/^url\(\s*["']?([^"')]+)["']?\s*\)\s*(.*)$/) ??
      rule.params.match(/^["']([^"']+)["']\s*(.*)$/);
    if (!m || !/^https?:/.test(m[1])) continue;
    let text: string;
    try {
      text = await importText(m[1]);
    } catch (e) {
      console.error(`  import ${m[1]}: ${(e as Error).message}`);
      continue;
    }
    const media = m[2].trim();
    const parsed = postcss.parse(text);
    if (media) {
      const at = postcss.atRule({ name: "media", params: media });
      at.append(parsed.nodes);
      rule.replaceWith(at);
    } else rule.replaceWith(parsed.nodes);
  }
}

// Sites force their page background with !important (YouTube:
// `html[dark] { background-color: #0f0f0f !important }`), which beats the
// styles' plain `:root { background: @base }` even in Stylus. Page-level
// background declarations are made !important; the styles' selectors are at
// least as specific, so they win again.
// deno-lint-ignore no-explicit-any
function importantPageBackground(root: any) {
  const page = /^(?::root|html)(?:\[[^\]]*\]|:not\([^)]*\)|\.[\w-]+)*$/;
  // deno-lint-ignore no-explicit-any
  root.walkRules((rule: any) => {
    if (!rule.selectors.every((sel: string) => page.test(sel.trim()))) return;
    // deno-lint-ignore no-explicit-any
    rule.walkDecls(/^background(-color)?$/, (d: any) => void (d.important = true));
  });
}

// Stock Catppuccin hex values (hard-coded in some styles and imported themes)
// → the palette's color for the same name.
const recolor = (css: string, map: Map<string, string>) =>
  map.size ? css.replace(/#[0-9a-fA-F]{6}\b/g, (h) => map.get(h.toLowerCase()) ?? h) : css;

async function compile(slug: string, slot: string | null, hexMap: Map<string, string>): Promise<Section[]> {
  let src = Deno.readTextFileSync(`${cacheDir}/src/${slug}.less`);
  const block = src.match(/\/\* ==UserStyle==[\s\S]*?==\/UserStyle== \*\//)?.[0];
  if (!block) throw new Error("no ==UserStyle== block");
  const vars = meta.parse(block, { mandatoryKeys: [] }).metadata.vars ?? {};
  // Default values the way Stylus's simplifyUsercssVars() turns them into LESS.
  const modifyVars: Record<string, string> = {};
  for (const [name, v] of Object.entries<Record<string, unknown>>(vars)) {
    let value = v.default as string;
    if (v.type === "select" || v.type === "dropdown" || v.type === "image") {
      value = ((v.options ?? []) as { name: string; value: string }[]).find((o) => o.name === value)?.value ?? value;
    } else if (v.type === "number" || v.type === "range") value = `${value}${v.units ?? ""}`;
    modifyVars[name] = `${value}`;
  }
  // Both flavors on the slot holding the palette.
  if (slot) for (const f of ["darkFlavor", "lightFlavor"]) if (f in modifyVars) modifyVars[f] = slot;
  src = src.replace(LIB_IMPORT, (_m, mod: string) => `@import "${cacheDir}/build/${libPath(mod)}";`);
  // As Stylus compiles usercss: parens-division math, variables via modifyVars.
  const out = await less.render(src, { filename: `${slug}.less`, math: "parens-division", modifyVars });
  return await sectionsOf(out.css, hexMap);
}

async function sectionsOf(css: string, hexMap: Map<string, string>): Promise<Section[]> {
  const root = postcss.parse(css);
  await inlineImports(root);
  importantPageBackground(root);
  const sections: Section[] = [];
  root.each((node) => {
    if (node.type === "atrule" && /^(-moz-)?document$/.test(node.name)) {
      const css = recolor((node.nodes ?? []).map((n) => n.toString()).join("\n"), hexMap);
      const m = parseMatches(node.params);
      if (m.length && css.trim()) sections.push({ m, css });
    } else if (node.type !== "comment" && node.toString().trim()) {
      // Code outside any @-moz-document applies to every site in Stylus too.
      sections.push({ m: [["url-prefix", ""]], css: recolor(node.toString(), hexMap) });
    }
  });
  return sections;
}

// Local fixes on top of upstream styles: patches/<slug>.less, plain LESS with
// @-moz-document sections and the palette as variables (@base, @text, @accent, ...).
async function patchSections(slug: string, pal: Palette): Promise<Section[]> {
  let src: string;
  try {
    src = Deno.readTextFileSync(`${here}patches/${slug}.less`);
  } catch {
    return [];
  }
  const prelude = NAMES.map((n) => `@${n}: ${pal[n]};`).join("\n") + `\n@accent: ${pal.mauve};\n`;
  const out = await less.render(prelude + src, { filename: `patches/${slug}.less`, math: "parens-division" });
  return await sectionsOf(out.css, new Map());
}

async function build(args: string[]) {
  let pal: Palette | null = null;
  let source = "stock";
  const pi = args.indexOf("--palette");
  const file = pi >= 0 ? args[pi + 1] : Deno.env.get("USERSTYLES_PALETTE");
  if (args.includes("--omarchy")) {
    pal = toCatppuccin(omarchyInput());
    source = "omarchy";
  } else if (!args.includes("--stock") && file) {
    pal = toCatppuccin(noctaliaInput(file));
    source = `noctalia (${file})`;
  }
  const slot = pal ? (isDark(pal.base) ? "mocha" : "latte") : null;
  const hexMap = new Map<string, string>();
  if (pal && slot) {
    const stock = stockPalette(slot);
    for (const n of NAMES) hexMap.set(stock[n].toLowerCase(), pal[n]);
  }
  // Lib modules as the styles will import them: std with the palette in, the
  // rest as fetched.
  const built = `${cacheDir}/build`;
  try { Deno.removeSync(built, { recursive: true }); } catch { /* none */ }
  for (const e of walkLess(`${cacheDir}/lib`)) {
    const rel = e.slice(`${cacheDir}/lib/`.length);
    Deno.mkdirSync(dirOf(`${built}/${rel}`), { recursive: true });
    Deno.writeTextFileSync(`${built}/${rel}`, rel === STD ? localLib(slot, pal) : Deno.readTextFileSync(e));
  }

  // dist/index.json names its version; that version's CSS is in
  // dist/css/<version>/. The CSS is written first and index.json replaced last
  // (one rename), so a page never reads an index whose CSS isn't there yet. The
  // previous version stays for pages that read the old index a moment ago.
  const version = `${Date.now()}`;
  const cssDir = `${distDir}/css/${version}`;
  Deno.mkdirSync(cssDir, { recursive: true });
  const index: { slug: string; name: string; sections: Match[][] }[] = [];
  let failed = 0;
  for (const slug of slugs()) {
    try {
      const secs = [...await compile(slug, slot, hexMap), ...await patchSections(slug, pal ?? stockPalette("mocha"))];
      const src = Deno.readTextFileSync(`${cacheDir}/src/${slug}.less`);
      const name = src.match(/@name\s+(.+)/)?.[1].trim() ?? slug;
      index.push({ slug, name, sections: secs.map((s) => s.m) });
      Deno.writeTextFileSync(`${cssDir}/${slug}.json`, JSON.stringify(secs.map((s) => s.css)));
    } catch (e) {
      failed++;
      console.error(`build ${slug}: ${(e as Error).message?.split("\n")[0]}`);
    }
  }
  const tmp = `${distDir}/.index.${version}.json`;
  Deno.writeTextFileSync(tmp, JSON.stringify({ version, source, slot, palette: pal, styles: index }));
  let previous: string | undefined;
  try {
    previous = JSON.parse(Deno.readTextFileSync(`${distDir}/index.json`)).version;
  } catch { /* first build */ }
  Deno.renameSync(tmp, `${distDir}/index.json`);
  for (const e of Deno.readDirSync(`${distDir}/css`)) {
    if (e.name !== version && e.name !== previous) Deno.removeSync(`${distDir}/css/${e.name}`, { recursive: true });
  }
  console.log(`built ${index.length} styles (${failed} failed) from ${source}${slot ? `, slot ${slot}` : ""}`);
  if (failed) Deno.exit(1);
}

// One build or update at a time, also when run by hand next to the hooks:
// they share the cache and dist/.
function lock() {
  Deno.mkdirSync(cacheDir, { recursive: true });
  const f = Deno.openSync(`${cacheDir}/build.lock`, { create: true, write: true });
  f.lockSync(true);
  return f;
}

if (import.meta.main) {
  const [cmd = "build", ...rest] = Deno.args;
  const held = lock();
  if (cmd === "update") await update();
  else if (cmd === "build") await build(rest);
  else await build(Deno.args);
  held.close();
}
