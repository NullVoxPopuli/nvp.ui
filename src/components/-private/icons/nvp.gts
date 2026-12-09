/**
 * Icons drawn for nvp.ui, under the nvp.ui MIT license.
 *
 * An icon goes here only when Material Symbols has no match.
 */
import type { TOC } from "@ember/component/template-only";

/**
 * The 4-point star from the replay-repeat welcome art.
 * It has no fill, so the component sets it in CSS.
 */
export const Sparkle: TOC<{ Element: SVGSVGElement }> = <template>
  <svg viewBox="0 0 20 20" aria-hidden="true" focusable="false" ...attributes>
    <path d="M10 0Q10 10 20 10Q10 10 10 20Q10 10 0 10Q10 10 10 0Z" />
  </svg>
</template>;
