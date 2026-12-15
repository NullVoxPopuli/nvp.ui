# nvp.ui

UI Kit for building professional and sleek ember apps quickly.

## Install

```bash
pnpm add nvp.ui
```

## Set up

### Icons

nvp.ui imports its icons from `~icons/material-symbols/*`, and the app turns them into components with [unplugin-icons](https://github.com/unplugin/unplugin-icons).

```bash
pnpm add -D unplugin-icons @iconify-json/material-symbols
```

Add the plugin to `vite.config.mjs`:

```js
import icons from "unplugin-icons/vite";

export default defineConfig({
  plugins: [
    ember(),
    icons({
      scale: 1,
      compiler: {
        extension: "gjs",
        compiler: (svg) =>
          `export default <template>${svg.replace("<svg", "<svg ...attributes")}</template>;`,
      },
    }),
    babel({ babelHelpers: "runtime", extensions }),
  ],
});
```

`scale: 1` makes each icon as big as the text.
Do not use `compiler: "ember"`. It compiles each icon in the browser, so the app must ship the template compiler.

The types that unplugin-icons ships for Ember do not work. Add this file to the app, for example `types/icons.d.ts`:

```ts
declare module "~icons/*" {
  import type { ComponentLike } from "@glint/template";

  const Icon: ComponentLike<{ Element: SVGSVGElement }>;
  export default Icon;
}
```

The app can then import icons too. See [Icons](/Docs/1-get-started/icons).

### Keyboard focus

nvp.ui needs [tabster](https://tabster.io) for keyboard focus.
Tabster moves the focus with the arrow keys in [Tabs](/Docs/4-navigation/tabs), [Menu](/Docs/5-actions/menu), [MenuButton](/Docs/5-actions/menu-button), [Toolbar](/Docs/5-actions/toolbar) and [FileTree](/Docs/4-navigation/file-tree).
It also keeps the focus in the confirm step of an [InlineConfirmButton](/Docs/5-actions/inline-confirm-button), which [FileTree](/Docs/4-navigation/file-tree) uses for delete.

Call `setupTabster` from `ember-primitives/tabster` once, in the application route:

```ts
import Route from "@ember/routing/route";
import { setupTabster } from "ember-primitives/tabster";

export default class ApplicationRoute extends Route {
  async beforeModel() {
    await setupTabster(this);
  }
}
```

In tests, call `setupTabster(hooks)` from `ember-primitives/test-support` in each module that renders these components.

## Compatibility

- Vite 5+
- ember-source 7.3+
- Glint 1.0+

## Tools used

- [ember-primitives](https://ember-primitives.pages.dev/)
  The underlying styleless components which power most of the behaviors for this component library + design system
