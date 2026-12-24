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
         * Render the container once the list is there: in development,
         * a saved window that is not in `@tiles` throws an error.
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
 *
 * A maximized window covers the container, and the tiles under it keep their places.
 * While it covers them, the windows do not move.
 */
export declare class TileTree<T> extends Component<TileTreeSignature<T>> implements TileHost {
    #private;
    /**
     * The tree after the last move of a tile.
     * New and removed windows change the tree from there.
     */
    arranged: Tile<unknown> | null | undefined;
    /**
     * The maximized window, and the windows that it covers.
     * `ended` stays once a new window or the close of the maximized one ends it,
     * so that the maximize does not come back when the tiles change again.
     */
    covering: {
        item: unknown;
        covered: Set<unknown>;
        ended: boolean;
    } | undefined;
    /**
     * A new window ends the maximize, so that it shows.
     * A closed window that was maximized ends it too.
     */
    get maximized(): {
        item: unknown;
    } | undefined;
    isMaximized: (item: unknown) => boolean;
    /**
     * The window grows from its tile to the container, and shrinks back, as in a move.
     * A click is not in a render, so the move waits for the render.
     */
    toggleMaximized: (item: unknown) => void;
    get resizeLabel(): string;
    /**
     * The tree has a tile for each window, and only those.
     * It changes from the tree of the last render, so a new window
     * does not move the tiles that are already on the page.
     */
    get tree(): Tile<unknown> | null;
    sizeOf: (split: Split<unknown>, half: 0 | 1) => number | undefined;
    /**
     * A half without a `@minWidth` or `@minHeight` along the split keeps `MIN_SIZE`,
     * so that a drag cannot hide it.
     */
    minSizeOf: (split: Split<unknown>, half: 0 | 1) => number | `${number}px`;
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
    /**
     * The container can not get smaller than the `@minWidth` and `@minHeight` of its tiles,
     * with its padding.
     * The tree changes when a tile opens, closes, or moves.
     */
    get minimum(): {
        width: number;
        height: number;
    };
    keepMinimum: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: [{
                width: number;
                height: number;
            }];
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