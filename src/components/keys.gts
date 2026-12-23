import "./variables.css";
import "./keys.css";

import {
  Key as PrimitiveKey,
  KeyCombo as PrimitiveKeyCombo,
} from "ember-primitives/components/keys";

import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

export interface KeySignature {
  /**
   * The `<kbd>` element.
   */
  Element: HTMLElement;
  Blocks: {
    /**
     * The label of the key, for example `Esc` or `Z`.
     */
    default: [];
  };
}

/**
 * A key, styled as a keycap.
 */
export const Key: TOC<KeySignature> = <template>
  <PrimitiveKey class="nvp__key" ...attributes>{{yield}}</PrimitiveKey>
</template>;

export interface KeyComboSignature {
  /**
   * The `<span>` around the keys.
   */
  Element: HTMLElement;
  Args: {
    /**
     * The keys to press together.
     *
     * A string splits on `+`: `"Ctrl+Shift+Z"` is three keys.
     * To show the `+` key, pass an array.
     */
    keys: string[] | string;
    /**
     * The keys to show on a Mac, for example `"⌘+Shift+Z"`. Default: `@keys`.
     */
    mac?: string[] | string;
  };
}

/**
 * Keys to press together, with a `+` between them.
 */
export const KeyCombo: TOC<KeyComboSignature> = <template>
  <PrimitiveKeyCombo class="nvp__key-combo" @keys={{@keys}} @mac={{@mac}} ...attributes />
</template>;

export interface ShortcutSignature {
  /**
   * The `<div>` around the `<dt>` and `<dd>` of a shortcut.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The keys, as in `KeyCombo`. Omit it if you use the `<:keys>` block.
     */
    keys?: string[] | string;
    /**
     * The keys to show on a Mac, as in `KeyCombo`.
     */
    mac?: string[] | string;
  };
  Blocks: {
    /**
     * What the shortcut does.
     */
    default: [];
    /**
     * Replaces `@keys`, for keys that are not one combo, such as "1 to 9".
     */
    keys: [];
  };
}

export interface ShortcutsSignature {
  /**
   * The `<dl>` element.
   */
  Element: HTMLDListElement;
  Blocks: {
    default: [
      {
        /**
         * A shortcut and what it does.
         */
        Item: ComponentLike<ShortcutSignature>;
      },
    ];
  };
}

const Shortcut: TOC<ShortcutSignature> = <template>
  <div class="nvp__shortcuts__item" ...attributes>
    <dt>
      {{#if (has-block "keys")}}
        {{yield to="keys"}}
      {{else if @keys}}
        <KeyCombo @keys={{@keys}} @mac={{@mac}} />
      {{/if}}
    </dt>
    <dd>{{yield}}</dd>
  </div>
</template>;

/**
 * A list of keyboard shortcuts.
 */
export const Shortcuts: TOC<ShortcutsSignature> = <template>
  <dl class="nvp__shortcuts" ...attributes>
    {{yield (hash Item=Shortcut)}}
  </dl>
</template>;
