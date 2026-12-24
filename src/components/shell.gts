import Component from "@glimmer/component";
import { registerDestructor } from "@ember/destroyable";

import { colorScheme } from "ember-primitives/color-scheme";

import type Owner from "@ember/owner";

interface Signature {
  Blocks: { default: [] };
}

function setBodyClass(scheme: string | undefined) {
  const isDark = scheme === "dark";

  document.body.classList.toggle("theme-dark", isDark);
  document.body.classList.toggle("theme-light", !isDark);
}

/**
 * Keeps a `theme-light` or `theme-dark` class on `<body>` while it is rendered.
 *
 * ember-primitives reads the saved scheme from localStorage, or else the
 * `prefers-color-scheme` of the user, when `ember-primitives/color-scheme` loads.
 */
export class Shell extends Component<Signature> {
  constructor(owner: Owner, args: object) {
    super(owner, args);

    const update = (scheme: string) => setBodyClass(scheme);

    setBodyClass(colorScheme.current);
    colorScheme.on.update(update);

    registerDestructor(this, () => {
      colorScheme.off.update(update);
      document.body.classList.remove("theme-dark", "theme-light");
    });
  }

  <template>
    {{! template-lint-disable no-yield-only }}
    {{yield}}
  </template>
}
