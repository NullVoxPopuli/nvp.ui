/**
 * unplugin-icons ships these types for `compiler: "ember"`,
 * but its `~icons/*` module exports an undeclared name, so every icon is `any`.
 */
declare module "~icons/*" {
  import type { ComponentLike } from "@glint/template";

  const Icon: ComponentLike<{ Element: SVGSVGElement }>;
  export default Icon;
}
