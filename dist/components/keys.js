import "./keys.css"
import '../variables-goOgJf2v.js';
import { Key as Key$1, KeyCombo as KeyCombo$1 } from 'ember-primitives/components/keys';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * One key, styled as a keycap.
 */
const Key = setComponentTemplate(precompileTemplate("<PrimitiveKey class=\"nvp__key\" ...attributes>{{yield}}</PrimitiveKey>", {
  strictMode: true,
  scope: () => ({
    PrimitiveKey: Key$1
  })
}), templateOnly());
/**
 * Keys to press together, with a `+` between each key.
 */
const KeyCombo = setComponentTemplate(precompileTemplate("<PrimitiveKeyCombo class=\"nvp__key-combo\" @keys={{@keys}} @mac={{@mac}} ...attributes />", {
  strictMode: true,
  scope: () => ({
    PrimitiveKeyCombo: KeyCombo$1
  })
}), templateOnly());
const Shortcut = setComponentTemplate(precompileTemplate("<div class=\"nvp__shortcuts__item\" ...attributes>\n  <dt>\n    {{#if (has-block \"keys\")}}\n      {{yield to=\"keys\"}}\n    {{else if @keys}}\n      <KeyCombo @keys={{@keys}} @mac={{@mac}} />\n    {{/if}}\n  </dt>\n  <dd>{{yield}}</dd>\n</div>", {
  strictMode: true,
  scope: () => ({
    KeyCombo
  })
}), templateOnly());
/**
 * A list of keyboard shortcuts, as a description list.
 */
const Shortcuts = setComponentTemplate(precompileTemplate("<dl class=\"nvp__shortcuts\" ...attributes>\n  {{yield (hash Item=Shortcut)}}\n</dl>", {
  strictMode: true,
  scope: () => ({
    Shortcut
  })
}), templateOnly());

export { Key, KeyCombo, Shortcuts };
//# sourceMappingURL=keys.js.map
