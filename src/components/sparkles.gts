import "./variables.css";
import "./sparkles.css";

import { Icon } from "./-private/icon.gts";
import Sparkle from "./-private/icons/sparkle.svg";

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
    <Icon @svg={{Sparkle}} class="nvp__sparkles__star" data-at="start" />
    <Icon @svg={{Sparkle}} class="nvp__sparkles__star" data-at="top" />
    <Icon @svg={{Sparkle}} class="nvp__sparkles__star" data-at="end" />
  </span>
</template>;
