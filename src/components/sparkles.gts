import "./variables.css";
import "./sparkles.css";

import type { TOC } from "@ember/component/template-only";

export interface SparklesSignature {
  /**
   * An inline `<span>` around the content.
   */
  Element: HTMLSpanElement;
  Blocks: {
    /**
     * The content to sparkle around.
     */
    default: [];
  };
}

/**
 * The 4-point star from the replay-repeat welcome art.
 */
const Star: TOC<{ Args: { at: string } }> = <template>
  <svg
    class="nvp__sparkles__star"
    data-at={{@at}}
    viewBox="0 0 20 20"
    aria-hidden="true"
    focusable="false"
  >
    <path d="M10 0Q10 10 20 10Q10 10 10 20Q10 10 0 10Q10 10 10 0Z" />
  </svg>
</template>;

/**
 * Decorative stars that twinkle around some content.
 *
 * The stars are `aria-hidden` and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the stars hold still.
 */
export const Sparkles: TOC<SparklesSignature> = <template>
  <span class="nvp__sparkles" ...attributes>
    {{yield}}
    <Star @at="start" />
    <Star @at="top" />
    <Star @at="end" />
  </span>
</template>;
