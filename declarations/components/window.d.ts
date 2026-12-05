import "./variables.css";
import "./focus.css";
import "./window.css";
import type { TOC } from "@ember/component/template-only";
export interface WindowSignature {
    /**
     * The native `<dialog>` element, shown without a backdrop.
     */
    Element: HTMLDialogElement;
    Args: {
        /**
         * The text of the heading in the title bar.
         *
         * The heading is the accessible name of the window.
         */
        title: string;
        /**
         * Called when the user clicks the close button,
         * or presses Escape with the focus in the window.
         * The caller removes the window.
         *
         * Without it, the window has no close button.
         */
        onClose?: () => void;
        /**
         * Accessible name of the close button. Default: `"Close"`.
         */
        closeLabel?: string;
    };
    Blocks: {
        /**
         * The body of the window. It scrolls when it is too tall for the viewport.
         */
        default: [];
        /**
         * Actions at the bottom of the window.
         *
         * Without this block, the window has no footer.
         */
        footer: [];
    };
}
/**
 * A window that does not block the page.
 * Many windows can be open at the same time.
 *
 * The window is open while it renders, so wrap it in an `{{#if}}` or an `{{#each}}`.
 * It renders at the end of `<body>`, above the page.
 * A pointer drag on the title bar moves it, inside the viewport.
 * A pointer drag on an edge or a corner resizes it.
 * The window that last got the focus, or a click, is in front.
 *
 * Inside a `WindowContainer`, the window fills its tile and does not float.
 * A drag on the title bar moves it to another tile.
 */
export declare const Window: TOC<WindowSignature>;
//# sourceMappingURL=window.d.ts.map