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
     * The content to aberration.
     * It renders three times, so keep it short and static.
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
 * Content with colored fringes, like the color edges of a cheap camera lens.
 *
 * The copies are `aria-hidden`, `inert`, and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the copies hold still.
 */
export const Aberration: TOC<AberrationSignature> = <template>
  <span class="nvp__aberration" ...attributes>
    <Copy @at="before">{{yield}}</Copy>
    <Copy @at="after">{{yield}}</Copy>
    <span class="nvp__aberration__content">{{yield}}</span>
  </span>
</template>;
