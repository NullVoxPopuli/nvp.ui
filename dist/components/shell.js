import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import { colorScheme } from 'ember-primitives/color-scheme';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';

function setBodyClass(scheme) {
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
class Shell extends Component {
  constructor(owner, args) {
    super(owner, args);
    const update = scheme => setBodyClass(scheme);
    setBodyClass(colorScheme.current);
    colorScheme.on.update(update);
    registerDestructor(this, () => {
      colorScheme.off.update(update);
      document.body.classList.remove("theme-dark", "theme-light");
    });
  }
  static {
    setComponentTemplate(precompileTemplate("{{!-- template-lint-disable no-yield-only --}}\n{{yield}}", {
      strictMode: true
    }), this);
  }
}

export { Shell };
//# sourceMappingURL=shell.js.map
