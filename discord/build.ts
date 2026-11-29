// Catppuccin for Discord (catppuccin/discord), compiled with the active shell's
// palette into a Vencord theme.
//
//   deno run -A discord/build.ts update            fetch the theme source and its
//                                                  Sass packages into the cache
//   deno run -A discord/build.ts build --palette FILE | --omarchy | --stock
//
// The palette goes through the same mapping as the browser userstyles
// (browser/userstyles/build.ts toCatppuccin, docs/design-system.md): the Mocha
// palette module is replaced by it, and Discord's accent ($brand, blue upstream)
// is the palette's primary like everywhere else. Output:
// ~/.config/Vencord/themes/noctalia.theme.css (and Vesktop's themes folder when
// it exists); Vencord reloads it when the file changes.
import sass from "npm:sass@1.58.0"; // what catppuccin/discord builds with
import { noctaliaInput, omarchyInput, toCatppuccin } from "../browser/userstyles/build.ts";

type Palette = ReturnType<typeof toCatppuccin>;

const COMMIT = "b9b5547f0b32296d2389716ef606de87b3c1e7c7"; // catppuccin/discord, read 2026-11-29
const PACKAGES = { palette: "1.7.1", highlightjs: "1.0.1" }; // @catppuccin/*, as in its yarn.lock
const HOME = Deno.env.get("HOME");
const cacheDir = `${Deno.env.get("XDG_CACHE_HOME") ?? `${HOME}/.cache`}/catppuccin-discord`;
const TARGETS = [`${HOME}/.config/Vencord/themes`, `${HOME}/.config/vesktop/themes`];
const OUT_NAME = "noctalia.theme.css";

async function fetchTo(url: string, dir: string, strip: number) {
  const r = await fetch(url);
  if (!r.ok) throw new Error(`${r.status} ${url}`);
  Deno.mkdirSync(dir, { recursive: true });
  const tar = new Deno.Command("tar", { args: ["xz", "-C", dir, `--strip-components=${strip}`], stdin: "piped" }).spawn();
  await r.body!.pipeTo(tar.stdin);
  if (!(await tar.status).success) throw new Error(`tar failed for ${url}`);
}

async function update() {
  try { Deno.removeSync(cacheDir, { recursive: true }); } catch { /* none */ }
  await fetchTo(`https://codeload.github.com/catppuccin/discord/tar.gz/${COMMIT}`, `${cacheDir}/discord`, 1);
  for (const [name, version] of Object.entries(PACKAGES)) {
    await fetchTo(`https://registry.npmjs.org/@catppuccin/${name}/-/${name}-${version}.tgz`,
      `${cacheDir}/node_modules/@catppuccin/${name}`, 1);
  }
  console.log(`fetched catppuccin/discord ${COMMIT.slice(0, 7)} and @catppuccin/{palette,highlightjs}`);
}

const NAMES = ["rosewater", "flamingo", "pink", "mauve", "red", "maroon", "peach", "yellow", "green", "teal",
  "sky", "sapphire", "blue", "lavender", "text", "subtext1", "subtext0", "overlay2", "overlay1", "overlay0",
  "surface2", "surface1", "surface0", "base", "mantle", "crust"] as const;

function copyDir(from: string, to: string) {
  Deno.mkdirSync(to, { recursive: true });
  for (const e of Deno.readDirSync(from)) {
    if (e.isDirectory) copyDir(`${from}/${e.name}`, `${to}/${e.name}`);
    else Deno.copyFileSync(`${from}/${e.name}`, `${to}/${e.name}`);
  }
}

/** The theme's CSS with `pal` as the Mocha palette and primary as the accent;
 *  null keeps Catppuccin's own Mocha. */
export function compileTheme(pal: Palette | null): string {
  const work = Deno.makeTempDirSync({ prefix: "catppuccin-discord-" });
  try {
    // Sources and packages, with the Mocha palette replaced.
    copyDir(`${cacheDir}/discord/src`, `${work}/src`);
    copyDir(`${cacheDir}/node_modules`, `${work}/node_modules`);
    const scss = `${work}/node_modules/@catppuccin/palette/scss`;
    const swap = new Map<string, string>();
    if (pal) {
    // Flavor module (`@use ".../mocha" as *`): one variable per name.
    const stockMocha = Deno.readTextFileSync(`${scss}/_mocha.scss`);
    const stock: Record<string, string> = {};
    for (const m of stockMocha.matchAll(/^\$([a-z0-9]+):\s*(#[0-9a-fA-F]{6});/gm)) stock[m[1]] = m[2].toLowerCase();
    Deno.writeTextFileSync(`${scss}/_mocha.scss`, NAMES.map((n) => `$${n}: ${pal[n]};`).join("\n") + "\n");
    // The map module highlight.js reads: swap the mocha entry's values.
    const map = Deno.readTextFileSync(`${scss}/_catppuccin.scss`);
    const start = map.indexOf('"mocha": (');
    if (start < 0) throw new Error("no mocha entry in @catppuccin/palette/scss/_catppuccin.scss");
    const end = map.indexOf(")", start + 10);
    const mocha = map.slice(start, end).replace(/"([a-z0-9]+)":\s*#[0-9a-fA-F]{6}/g,
      (all, n: string) => (n in pal ? `"${n}": ${pal[n as keyof Palette]}` : all));
    Deno.writeTextFileSync(`${scss}/_catppuccin.scss`, map.slice(0, start) + mocha + map.slice(end));
    for (const n of NAMES) swap.set(stock[n], pal[n]);
    }

    // Name it for Vencord's theme list; accent = primary (mauve slot) instead of blue.
    const entry = `${work}/src/catppuccin-mocha.theme.scss`;
    let src = Deno.readTextFileSync(entry);
    src = src.replace(/@name Catppuccin Mocha/, "@name Noctalia (Catppuccin)")
      .replace(/@description .*/, "@description Catppuccin Mocha in the shell's colors (dotfiles: discord/build.ts)")
      .replace(/\$brand: \$blue;/g, "$brand: $mauve;");
    Deno.writeTextFileSync(entry, src);

    const out = sass.compile(entry, {
      loadPaths: [`${work}/node_modules`, `${work}/src`],
      style: "expanded",
      logger: { warn() {}, debug() {} }, // upstream relies on deprecated @import/darken()
    });
    // Stock Mocha hex values written into the sources directly → the palette's.
    return out.css.replace(/#[0-9a-fA-F]{6}\b/g, (h) => swap.get(h.toLowerCase()) ?? h);
  } finally {
    Deno.removeSync(work, { recursive: true });
  }
}

function install(css: string): string[] {
  const written: string[] = [];
  for (const dir of TARGETS) {
    // Only where the client keeps its themes; Vencord's folder is made for it.
    if (!dir.includes("/Vencord/") && !existsDir(dir)) continue;
    Deno.mkdirSync(dir, { recursive: true });
    const tmp = `${dir}/.${OUT_NAME}.tmp`;
    Deno.writeTextFileSync(tmp, css);
    Deno.renameSync(tmp, `${dir}/${OUT_NAME}`); // atomic: the client never reads half a file
    written.push(`${dir}/${OUT_NAME}`);
  }
  return written;
}

function existsDir(p: string) {
  try {
    return Deno.statSync(p).isDirectory;
  } catch {
    return false;
  }
}

function paletteFrom(args: string[]): Palette | null {
  if (args.includes("--stock")) return null;
  if (args.includes("--omarchy")) return toCatppuccin(omarchyInput());
  const i = args.indexOf("--palette");
  const file = i >= 0 ? args[i + 1] : undefined;
  if (!file) throw new Error("build needs --palette FILE, --omarchy or --stock");
  return toCatppuccin(noctaliaInput(file));
}

if (import.meta.main) {
  const [cmd = "build", ...rest] = Deno.args;
  if (cmd === "update") await update();
  else if (cmd === "build") {
    if (!existsDir(`${cacheDir}/discord`)) await update();
    const css = compileTheme(paletteFrom(rest));
    for (const f of install(css)) console.log(`wrote ${f}`);
  } else {
    console.error("usage: build.ts update | build --palette FILE | --omarchy | --stock");
    Deno.exit(2);
  }
}
