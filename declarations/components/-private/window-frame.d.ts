import "../variables.css";
import "../focus.css";
import "./window-frame.css";
import type { TOC } from "@ember/component/template-only";
import type { ModifierLike } from "@glint/template";
/**
 * The arguments that a `FloatingWindow` and a `Tile` share.
 */
export interface WindowFrameArgs {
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
    /**
     * Set to `false` for a window with no title bar, such as a command palette.
     * The window then has no close button.
     * A thin strip at the top shows on hover, and a drag on it moves the window.
     * The `@title` is still its accessible name, and Escape still calls `@onClose`.
     *
     * Default: `true`.
     */
    decorations?: boolean;
}
export interface WindowFrameBlocks {
    /**
     * The body of the window. It scrolls when it is too tall for its space.
     */
    default: [];
    /**
     * Actions at the bottom of the window.
     *
     * Without this block, the window has no footer.
     */
    footer: [];
}
/**
 * The title bar, the body and the footer, inside a `<dialog>` or a `<section>`.
 * `@moveWith` is what a drag on the title bar does: move a floating window, or move a tile.
 */
export declare const Frame: TOC<{
    Args: WindowFrameArgs & {
        titleId: string;
        /**
         * Only a tile can be maximized. Without it, there is no maximize button.
         */
        onMaximize?: () => void;
        maximized?: boolean;
        moveWith: ModifierLike<{
            Element: HTMLElement;
        }>;
        hasFooter: boolean;
    };
    Blocks: WindowFrameBlocks;
}>;
//# sourceMappingURL=window-frame.d.ts.map