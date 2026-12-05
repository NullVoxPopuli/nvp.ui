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
         * The content to glitch.
         * It renders three times, so keep it short and static.
         */
        default: [];
    };
}
/**
 * Content that tears into skewed, colored slices, like a broken video signal.
 * On hover or focus, it glitches without a pause.
 *
 * The copies are `aria-hidden`, `inert`, and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the copies hold still.
 */
export declare const Glitch: TOC<GlitchSignature>;
//# sourceMappingURL=glitch.d.ts.map