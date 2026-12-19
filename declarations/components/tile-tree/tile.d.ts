import type { WindowFrameArgs, WindowFrameBlocks } from '../-private/window-frame';
import type { TOC } from "@ember/component/template-only";
export interface TileSignature {
    /**
     * The `<section>` element, a region of the page.
     */
    Element: HTMLElement;
    Args: WindowFrameArgs & {
        /**
         * The part of a new split that this tile asks for, in percent.
         * The tile asks when it opens and when a drag moves it to a new place.
         * The other half of the split gets the rest.
         *
         * Without it, the two halves of a new split are the same size.
         */
        size?: number;
    };
    Blocks: WindowFrameBlocks;
}
/**
 * A window that fills a tile of a `TileTree`.
 * It is a `<section>`, a region of the page, so it does not take the focus when it renders.
 *
 * A drag on the title bar moves it to another tile.
 * Without decorations, a drag on the strip at the top does the same.
 * Outside a `TileTree`, it renders in place.
 */
export declare const Tile: TOC<TileSignature>;
//# sourceMappingURL=tile.d.ts.map