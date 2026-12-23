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
     * The content.
     */
    default: [];
  };
}

/**
 * Adds decorative, twinkling stars around its content.
 *
 * With `prefers-reduced-motion: reduce`, the stars do not move.
 */
export const Sparkles: TOC<SparklesSignature> = <template>
  <span class="nvp__sparkles" ...attributes>
    {{yield}}
    <Icon @svg={{Sparkle}} class="nvp__sparkles__star" data-at="start" />
    <Icon @svg={{Sparkle}} class="nvp__sparkles__star" data-at="top" />
    <Icon @svg={{Sparkle}} class="nvp__sparkles__star" data-at="end" />
  </span>
</template>;
