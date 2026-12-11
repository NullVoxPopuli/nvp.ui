import "./variables.css";
import "./window-container.css";
import Component from "@glimmer/component";
import type { Split, Tile } from "./-private/tile-tree.ts";
import type { TileHost } from "./-private/window-tiles.ts";
export interface WindowContainerSignature<T> {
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
        windows: readonly T[];
        /**
         * Accessible name of the handles between the tiles.
         * Default: `"Resize windows"`.
         */
        resizeLabel?: string;
        /**
         * The `localStorage` key that keeps the tiles and their sizes
         * after a reload. Without it, the layout is not saved.
         *
         * The layout knows a window by its index in `@windows`,
         * so keep the list, in its order, after a reload too.
         */
        storageKey?: string;
    };
    Blocks: {
        /**
         * Renders once for each item.
         * Put a `<Window>` in it: the window fills its tile, and does not float.
         */
        default: [item: T];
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
export declare class WindowContainer<T> extends Component<WindowContainerSignature<T>> implements TileHost {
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
}
//# sourceMappingURL=window-container.d.ts.map