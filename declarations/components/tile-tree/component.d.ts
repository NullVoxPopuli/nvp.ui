import "../variables.css";
import "./styles.css";
import Component from "@glimmer/component";
import type { TileHost } from "../-private/window-tiles.ts";
import type { Split, Tile, WindowLayout, WindowTile } from "./tree.ts";
export interface TileTreeSignature<T> {
    /**
     * The box that the tiles fill. Give it a height.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * One tile for each item, in a tree of splits.
         * A new item splits the tile that last had the focus.
         * When an item goes away, the other half of its split takes the space.
         */
        tiles: readonly T[];
        /**
         * Accessible name of the handles between the tiles.
         * Default: `"Resize windows"`.
         */
        resizeLabel?: string;
        /**
         * The `localStorage` key that keeps the tiles and their sizes
         * after a reload. Without it, the layout is not saved.
         *
         * The layout knows a window by its index in `@tiles`,
         * so keep the list, in its order, after a reload too.
         */
        storageKey?: string;
        /**
         * The tiles and their sizes when there is no saved layout,
         * for example on the first visit.
         * It has the shape that `@storageKey` saves:
         * a window is its index in `@tiles`,
         * and a split has its orientation and the sizes of its two halves in percent.
         *
         * A window that the layout does not place splits a tile, as a new window does.
         */
        defaultLayout?: WindowLayout;
    };
    Blocks: {
        /**
         * Renders once for each item.
         * Put a `<Window>` in it: the window fills its tile, and does not float.
         *
         * `tile` moves the window, moves the focus from it, or turns its split,
         * for example from keyboard shortcuts.
         */
        default: [item: T, tile: WindowTile];
    };
}
/**
 * Tiles the windows in it, as a tiling window manager does.
 *
 * Each window fills a tile of a tree of splits.
 * A drag on a handle between two tiles resizes them.
 * A drag on the title bar of a window, onto another tile,
 * moves the window to the side of that tile that is nearest to the pointer.
 */
export declare class TileTree<T> extends Component<TileTreeSignature<T>> implements TileHost {
    #private;
    /**
     * The tree after the last move of a tile.
     * New and removed windows change the tree from there.
     */
    arranged: Tile<unknown> | null | undefined;
    get resizeLabel(): string;
    /**
     * The tree has a tile for each window, and only those.
     * It changes from the tree of the last render, so a new window
     * does not move the tiles that are already on the page.
     */
    get tree(): Tile<unknown> | null;
    sizeOf: (split: Split<unknown>, half: 0 | 1) => number | undefined;
    sizesChanged: (split: Split<unknown>, sizes: number[]) => void;
    slotFor: (item: unknown) => HTMLElement;
    /**
     * A tile that moves takes its slot out of the page for a moment,
     * and the focus in it goes to `<body>`. This puts the focus back.
     * Other slots move too, and only the active window had the focus.
     */
    restoreFocus(slot: HTMLElement): void;
    attach: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: unknown[];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLElement;
    }>;
    attachDrop: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: unknown[];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLElement;
    }>;
    preview(item: unknown, x: number, y: number): void;
    drop(item: unknown, x: number, y: number): void;
    cancel(): void;
    tileFor: (item: unknown) => WindowTile;
}
//# sourceMappingURL=component.d.ts.map