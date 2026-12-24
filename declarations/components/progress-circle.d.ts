import "./progress-circle.css";
import type { TOC } from "@ember/component/template-only";
export interface Signature {
    /**
     * The `role="progressbar"` element.
     *
     * Give it a name with `aria-label` or `aria-labelledby`.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * How far along the progress is, from 0 to 100.
         * A value out of that range shows as 0 or 100.
         */
        value: number;
        /**
         * The CSS color of the filled part of the ring.
         */
        color: string;
    };
}
export declare const ProgressCircle: TOC<Signature>;
//# sourceMappingURL=progress-circle.d.ts.map