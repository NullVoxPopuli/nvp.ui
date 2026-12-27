import type { WindowFrameArgs, WindowFrameBlocks } from '../-private/window-frame';
import type { TOC } from "@ember/component/template-only";
export interface FloatingWindowSignature {
    /**
     * The native `<dialog>` element, shown without a backdrop.
     */
    Element: HTMLDialogElement;
    Args: WindowFrameArgs;
    Blocks: WindowFrameBlocks;
}
/**
 * A window that does not block the page.
 * Many windows can be open at the same time.
 *
 * The window is open while it renders, so wrap it in an `{{#if}}` or an `{{#each}}`.
 * It renders at the end of `<body>`, above the page, also when it renders inside a `Tile`.
 * A pointer drag on the title bar moves it, inside the viewport.
 * A pointer drag on an edge or a corner resizes it.
 * The window that last got the focus, or a click, is in front.
 *
 * To place windows side by side in the page instead, use a `TileTree` of `Tile`s.
 */
export declare const FloatingWindow: TOC<FloatingWindowSignature>;
//# sourceMappingURL=component.d.ts.map