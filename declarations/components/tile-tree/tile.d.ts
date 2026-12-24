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
        /**
         * The smallest width of the tile, in pixels, such as `"240px"`.
         * The tile keeps it when a handle moves and when the container gets narrower,
         * and the other tiles give up the space.
         *
         * Without it, a tile keeps 10% of a split side by side.
         */
        minWidth?: `${number}px`;
        /**
         * The smallest height of the tile, in pixels, such as `"240px"`.
         * The tile keeps it when a handle moves and when the container gets shorter,
         * and the other tiles give up the space.
         *
         * Without it, a tile keeps 10% of a split one above the other.
         */
        minHeight?: `${number}px`;
        /**
         * Set to `false` for a tile with no maximize button.
         * A tile without decorations has no title bar, so it has no maximize button either.
         *
         * Default: `true`.
         */
        maximizable?: boolean;
    };
    Blocks: WindowFrameBlocks;
}
/**
 * A window that fills a tile of a `TileTree`.
 * It is a `<section>`, a region of the page, so it does not take the focus when it renders.
 *
 * A drag on the title bar moves it to another tile.
 * The maximize button in the title bar makes it cover the whole `TileTree`,
 * and the restore button puts it back in its tile.
 * Without decorations, a drag on the strip at the top does the same.
 * Outside a `TileTree`, it renders in place.
 */
export declare const Tile: TOC<TileSignature>;
//# sourceMappingURL=tile.d.ts.map