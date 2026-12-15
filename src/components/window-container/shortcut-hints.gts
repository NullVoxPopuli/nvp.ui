import "../variables.css";
import "./styles.css";

import { Key, KeyCombo } from "../keys.gts";
import { DIRECTION_KEYS, learnLayout, letterOf } from "./shortcuts.ts";

import type { TOC } from "@ember/component/template-only";

export interface WindowShortcutHintsSignature {
  /**
   * The `<dl>` element. Give it a name with `aria-label` or `aria-labelledby`.
   */
  Element: HTMLDListElement;
}

/**
 * The keys of `windowShortcuts`, with the letters of the layout of the user.
 * While it is on the page, it learns the letters from each key press.
 */
export const WindowShortcutHints: TOC<WindowShortcutHintsSignature> = <template>
  <dl class="nvp__window-shortcut-hints" {{learnLayout}} ...attributes>
    <dt>Direction</dt>
    <dd>
      {{#each DIRECTION_KEYS as |shortcut index|}}
        {{~#if index}}, {{/if}}<Key>{{letterOf shortcut.code}}</Key>
        -
        {{shortcut.direction~}}
      {{/each}}
    </dd>

    <dt>Focus</dt>
    <dd><KeyCombo @keys="Super" @mac="⌘" /> + <em>direction</em></dd>

    <dt>Move</dt>
    <dd><KeyCombo @keys="Super+Shift" @mac="⌘+Shift" /> + <em>direction</em></dd>

    <dt>Rotate</dt>
    <dd><KeyCombo @keys="Super+R" @mac="⌘+R" /></dd>
  </dl>
</template>;
