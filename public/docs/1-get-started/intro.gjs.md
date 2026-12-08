# nvp.ui

UI Kit for building professional and sleek ember apps quickly.

## Install

```bash
pnpm add nvp.ui
```

## Set up

nvp.ui needs [tabster](https://tabster.io) for keyboard focus.
Tabster moves the focus with the arrow keys in [Tabs](/Docs/4-navigation/tabs), [Menu](/Docs/5-actions/menu), [MenuButton](/Docs/5-actions/menu-button) and [Toolbar](/Docs/5-actions/button-group).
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
