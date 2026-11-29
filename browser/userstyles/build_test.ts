// deno test -A browser/userstyles/build_test.ts
// The Catppuccin names follow docs/design-system.md on the Noctalia profile.
import { assert, assertEquals } from "jsr:@std/assert@1.0.13";
import { noctaliaInput, toCatppuccin } from "./build.ts";

const here = new URL(".", import.meta.url).pathname;
const t = JSON.parse(Deno.readTextFileSync(`${here}../../noctalia/tests/fixtures/tokens.json`)).dark;

// What noctalia/templates/userstyles-palette.json renders, from the fixture.
function rendered(): string {
  const file = Deno.makeTempFileSync({ suffix: ".json" });
  Deno.writeTextFileSync(file, JSON.stringify({
    surface: t.surface, on_surface: t.on_surface, on_surface_variant: t.on_surface_variant, primary: t.primary,
    red: t.terminal_normal_red, bright_red: t.terminal_bright_red, yellow: t.terminal_normal_yellow,
    green: t.terminal_normal_green, cyan: t.terminal_normal_cyan, bright_cyan: t.terminal_bright_cyan,
    blue: t.terminal_normal_blue, bright_blue: t.terminal_bright_blue, magenta: t.terminal_normal_magenta,
    bright_magenta: t.terminal_bright_magenta,
    surface_container_lowest: t.surface_container_lowest, surface_container_low: t.surface_container_low,
    surface_container: t.surface_container, surface_container_high: t.surface_container_high,
    surface_container_highest: t.surface_container_highest, outline_variant: t.outline_variant, outline: t.outline,
  }));
  return file;
}

Deno.test("noctalia palette: surfaces are Noctalia's roles", () => {
  const p = toCatppuccin(noctaliaInput(rendered()));
  assertEquals(p.base, t.surface);
  assertEquals(p.mantle, t.surface_container_low);
  assertEquals(p.crust, t.surface_container_lowest);
  assertEquals([p.surface0, p.surface1, p.surface2], [t.surface_container, t.surface_container_high, t.surface_container_highest]);
  assertEquals(p.overlay0, t.outline_variant);
  assertEquals(p.overlay1, t.outline);
  assertEquals(p.subtext1, t.on_surface_variant);
  assertEquals(p.text, t.on_surface);
  assertEquals(p.mauve, t.primary);
});

Deno.test("omarchy-shaped input without roles still derives surfaces", () => {
  const input = noctaliaInput(rendered());
  delete input.roles;
  const p = toCatppuccin(input);
  assertEquals(p.base, t.surface);
  assert(p.crust !== p.base && p.surface0 !== p.base);
});
