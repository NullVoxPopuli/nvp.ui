import "./variables.css";
import "./spinner.css";
import type { TOC } from "@ember/component/template-only";
export interface Signature {
    /**
     * The `role="progressbar"` element.
     *
     * The default name is "Loading".
     * Give it a better name with `aria-label` or `aria-labelledby`.
     */
    Element: HTMLSpanElement;
    Args: {
        /**
         * The width and height. Default: `"medium"`.
         */
        size?: "small" | "medium" | "large";
        /**
         * How fast the ring turns. Default: `"normal"`.
         */
        speed?: "slow" | "normal" | "fast";
        /**
         * How far along the work is, from 0 to 100.
         *
         * The arc grows to show it.
         * A value out of that range shows as 0 or 100.
         *
         * Leave it out when you do not know how long the work takes:
         * a short arc then turns around the ring.
         */
        progress?: number;
    };
}
export declare const Spinner: TOC<Signature>;
//# sourceMappingURL=spinner.d.ts.map