// deno test -A discord/build_test.ts   (needs `deno run -A discord/build.ts update` once)
// The Discord theme follows docs/design-system.md: same roles as Luciole, GTK
// and the browser for the same kind of area.
import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1.0.13";
import { noctaliaInput, toCatppuccin } from "../browser/userstyles/build.ts";
import { renderedPaletteFile, tokens as t } from "../browser/userstyles/testing.ts";
import { compileTheme } from "./build.ts";

const css = compileTheme(toCatppuccin(noctaliaInput(renderedPaletteFile())));
const dark = css.slice(0, css.indexOf(".theme-light")); // the dark block comes first
// Declarations of the theme root (`.visual-refresh.theme-dark, .visual-refresh
// .theme-dark`), not of nested rules that reuse a variable for one element.
const ROOT = ".visual-refresh.theme-dark, .visual-refresh .theme-dark";
const rootBodies = [...dark.matchAll(/([^{}]+)\{([^{}]*)\}/g)]
  .filter((m) => m[1].replace(/\/\*[\s\S]*?\*\//g, "").replace(/\s+/g, " ").trim() === ROOT)
  .map((m) => m[2]).join("\n");
const value = (name: string) =>
  [...rootBodies.matchAll(new RegExp(`--${name}:\\s*([^;!]+?)\\s*(?:!important)?;`, "g"))].at(-1)?.[1];

Deno.test("chat is surface", () => assertEquals(value("chat-background"), t.surface));
Deno.test("channel list (base-lower) is the sidebar role", () => assertEquals(value("background-base-lower"), t.surface_container_low));
Deno.test("server list (base-lowest) is surface_container_lowest", () => assertEquals(value("background-base-lowest"), t.surface_container_lowest));
Deno.test("accent (brand-500) is primary", () => assertEquals(value("brand-500"), t.primary));
Deno.test("text is on_surface", () => assertEquals(value("text-default"), t.on_surface));
Deno.test("no stock Mocha base left in the dark block", () => assert(!/#1e1e2e\b/i.test(dark)));
Deno.test("Vencord sees it under its own name", () => assertStringIncludes(css.slice(0, 400), "@name Noctalia"));
