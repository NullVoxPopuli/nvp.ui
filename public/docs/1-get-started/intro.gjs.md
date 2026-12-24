# nvp.ui

UI Kit for building professional and sleek ember apps quickly.

## Install

```bash
pnpm add nvp.ui
```

## Set up

### Icons

nvp.ui imports its icons as `.svg` files, and it's up to your app to turn those into components, via [@svg-jar/plugin](https://github.com/svg-jar/plugin).
All the icons end up in one sprite sheet, so each icon is only downloaded once.

```bash
pnpm add -D @svg-jar/plugin
```

Add the plugin to `vite.config.mjs`:

```js
import svgJar from "@svg-jar/plugin/vite";

export default defineConfig({
  plugins: [ember(), svgJar({ target: "ember" }), babel({ babelHelpers: "runtime", extensions })],
});
```

Add the types to `tsconfig.json`, before `vite/client`:

```json
{
  "compilerOptions": {
    "types": ["ember-source/types", "@svg-jar/plugin/client/ember", "vite/client"]
  }
}
```

After that, your app can import icons as well. See [Icons](/Docs/1-get-started/icons).

### Keyboard focus

nvp.ui uses [tabster](https://tabster.io) for keyboard focus. It's how the arrow keys move the focus in [Tabs](/Docs/5-navigation/tabs), [Menu](/Docs/6-actions/menu), [MenuButton](/Docs/6-actions/menu-button), [Toolbar](/Docs/6-actions/toolbar), and [FileTree](/Docs/5-navigation/file-tree), and how the focus stays in the confirm step of an [InlineConfirmButton](/Docs/6-actions/inline-confirm-button) (which [FileTree](/Docs/5-navigation/file-tree) uses for delete).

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
