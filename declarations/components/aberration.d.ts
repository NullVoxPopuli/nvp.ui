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
 * Content with colored fringes, like the color edges of a cheap camera lens.
 *
 * The copies are `aria-hidden`, `inert`, and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the copies hold still.
 */
export declare const Aberration: TOC<AberrationSignature>;
//# sourceMappingURL=aberration.d.ts.map