// deno test -A browser/userstyles/build_test.ts
// The Catppuccin names follow docs/design-system.md on the Noctalia profile.
import { assert, assertEquals } from "jsr:@std/assert@1.0.13";
import { noctaliaInput, toCatppuccin } from "./build.ts";
import { renderedPaletteFile, tokens as t } from "./testing.ts";

Deno.test("noctalia palette: surfaces are Noctalia's roles", () => {
  const p = toCatppuccin(noctaliaInput(renderedPaletteFile()));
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
  const input = noctaliaInput(renderedPaletteFile());
  delete input.roles;
  const p = toCatppuccin(input);
  assertEquals(p.base, t.surface);
  assert(p.crust !== p.base && p.surface0 !== p.base);
});
