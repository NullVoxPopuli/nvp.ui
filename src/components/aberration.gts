import "./variables.css";
import "./aberration.css";

import type { TOC } from "@ember/component/template-only";

export interface AberrationSignature {
  /**
   * An inline `<span>` around the content.
   */
  Element: HTMLSpanElement;
  Blocks: {
    /**
     * The content. It renders three times, so keep it short and static.
     */
    default: [];
  };
}

/**
 * A colored copy of the content behind the real content.
 * `inert` keeps links and buttons in the copy out of the tab order.
 */
const Copy: TOC<{ Args: { at: string }; Blocks: { default: [] } }> = <template>
  <span class="nvp__aberration__copy" data-at={{@at}} aria-hidden="true" inert>{{yield}}</span>
</template>;

/**
 * Adds colored fringes to its content, like the chromatic aberration of a camera lens.
 * Screen readers and the tab order get the content once.
 *
 * With `prefers-reduced-motion: reduce`, the fringes do not flicker.
 */
export const Aberration: TOC<AberrationSignature> = <template>
  <span class="nvp__aberration" ...attributes>
    <Copy @at="before">{{yield}}</Copy>
    <Copy @at="after">{{yield}}</Copy>
    <span class="nvp__aberration__content">{{yield}}</span>
  </span>
</template>;
