import "./variables.css";
import "./focus.css";
import "./button-group.css";
import "./toolbar.css";
import type { TOC } from "@ember/component/template-only";
export interface Signature {
    /**
     * The `role="toolbar"` element.
     *
     * Give it a name with `aria-label` or `aria-labelledby`.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * The direction of the toolbar, and so of the arrow keys that move the focus.
         *
         * Defaults to "horizontal": Left and Right Arrow.
         * With "vertical": Up and Down Arrow.
         */
        orientation?: "horizontal" | "vertical";
    };
    Blocks: {
        /**
         * The controls, usually in ButtonGroups.
         *
         * A line shows between two ButtonGroups.
         */
        default: [];
    };
}
export declare const Toolbar: TOC<Signature>;
//# sourceMappingURL=toolbar.d.ts.map