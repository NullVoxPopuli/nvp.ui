import "../variables.css";
import "./styles.css";
import type { TOC } from "@ember/component/template-only";
export interface LoadingSignature {
    /**
     * The `role="status"` element,
     * or the `role="progressbar"` element when `@progress` is set.
     * Set `--loading-size` to change its size.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * The text that a screen reader reads. Default: `"Loading"`.
         * It is not visible.
         */
        label?: string;
        /**
         * How far along the work is, from 0 to 100.
         * When it is set, the ring does not spin,
         * and an arc fills to the value.
         * A value out of that range shows as 0 or 100.
         */
        progress?: number;
        /**
         * A multiplier for the speed of the animation. Default: `1`.
         */
        speed?: number;
    };
}
/**
 * A loading indicator: a ring of glowing plasma, drawn by a WebGL shader.
 *
 * It is a `role="status"` region with a hidden label,
 * so a screen reader reads "Loading" when it shows.
 * With `@progress`, it is a `role="progressbar"` with the label as its name.
 *
 * The shader draws only while the canvas is on screen.
 * Under `prefers-reduced-motion: reduce`, it draws one still frame.
 * Without WebGL, a CSS ring shows instead.
 */
export declare const Loading: TOC<LoadingSignature>;
//# sourceMappingURL=component.d.ts.map