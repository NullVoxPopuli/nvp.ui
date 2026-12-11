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

const Star: TOC<{ Element: SVGSVGElement }> = <template>
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="0 0 20 20"
    width="1em"
    height="1em"
    fill="currentColor"
    aria-hidden="true"
    ...attributes
  ><path d="M10 0Q10 10 20 10Q10 10 10 20Q10 10 0 10Q10 10 10 0Z" /></svg>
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
    <Star class="nvp__sparkles__star" data-at="start" />
    <Star class="nvp__sparkles__star" data-at="top" />
    <Star class="nvp__sparkles__star" data-at="end" />
  </span>
</template>;
