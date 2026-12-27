import '../../variables-C-wD4isD.js';
import '../../styles-twCZ_Gj1.js';
import { KeyCombo, Key } from '../keys.js';
import { letterOf, DIRECTION_KEYS, learnLayout } from './shortcuts.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

/**
 * The keys of `windowShortcuts`, with the letters of the layout of the user.
 * While it is on the page, it learns the letters from each key press.
 */
const WindowShortcutHints = setComponentTemplate(precompileTemplate("<dl class=\"nvp__window-shortcut-hints\" {{learnLayout}} ...attributes>\n  <dt>Direction</dt>\n  <dd>\n    {{#each DIRECTION_KEYS as |shortcut index|}}\n      {{~#if index}}, {{/if}}<Key>{{letterOf shortcut.code}}</Key>\n      -\n      {{shortcut.direction~}}\n    {{/each}}\n  </dd>\n\n  <dt>Focus</dt>\n  <dd><KeyCombo @keys=\"Alt\" @mac=\"\u2325\" /> + <em>direction</em></dd>\n\n  <dt>Move</dt>\n  <dd><KeyCombo @keys=\"Alt+Shift\" @mac=\"\u2325+Shift\" /> + <em>direction</em></dd>\n\n  <dt>Rotate</dt>\n  <dd><KeyCombo @keys=\"Alt+R\" @mac=\"\u2325+R\" /></dd>\n</dl>", {
  strictMode: true,
  scope: () => ({
    learnLayout,
    DIRECTION_KEYS,
    Key,
    letterOf,
    KeyCombo
  })
}), templateOnly());

export { WindowShortcutHints };
//# sourceMappingURL=shortcut-hints.js.map
