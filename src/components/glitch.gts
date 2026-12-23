import "./variables.css";
import "./glitch.css";

import type { TOC } from "@ember/component/template-only";

export interface GlitchSignature {
  /**
   * An `inline-block` `<span>` around the content.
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
  <span class="nvp__glitch__copy" data-at={{@at}} aria-hidden="true" inert>{{yield}}</span>
</template>;

/**
 * Tears its content into colored slices, like a broken video signal.
 * On hover or focus, it glitches continuously.
 * Screen readers and the tab order get the content once.
 *
 * With `prefers-reduced-motion: reduce`, the slices do not move.
 */
export const Glitch: TOC<GlitchSignature> = <template>
  <span class="nvp__glitch" ...attributes>
    <Copy @at="before">{{yield}}</Copy>
    <Copy @at="after">{{yield}}</Copy>
    <span class="nvp__glitch__content">{{yield}}</span>
  </span>
</template>;
