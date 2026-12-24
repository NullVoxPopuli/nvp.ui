/**
 * `horizontal` puts the two halves side by side, `vertical` stacks them.
 */
export type Orientation = "horizontal" | "vertical";
/**
 * The side of a tile that a new or moved tile takes.
 */
export type Zone = "left" | "right" | "top" | "bottom";
/**
 * Where a window moves from its tile, as on the screen.
 */
export type Direction = "left" | "right" | "up" | "down";
/**
 * What the block of a `TileTree` can do with the tile of its window,
 * for example from keyboard shortcuts.
 */
export interface WindowTile {
    /**
     * Moves the window past the next tile in `direction`, as a drag does.
     * With no tile there, the window takes that whole side of the container.
     */
    move(direction: Direction): void;
    /**
     * Moves the focus to the window of the next tile in `direction`,
     * where its focus was the last time.
     */
    focus(direction: Direction): void;
    /**
     * Turns the split of the window a quarter turn clockwise.
     * Side by side becomes one above the other, and back, with the halves swapped.
     */
    rotate(): void;
}
export interface Leaf<T> {
    item: T;
}
/**
 * Each split has two halves, as in a dwindle layout.
 * A tile that leaves gives its space to the other half.
 */
export interface Split<T> {
    /**
     * Stays the same when a change deeper in the tree copies the split,
     * so that the sizes of its two halves stay with it.
     */
    id: number;
    orientation: Orientation;
    first: Tile<T>;
    second: Tile<T>;
}
export type Tile<T> = Leaf<T> | Split<T>;
export declare function isSplit<T>(tile: Tile<T>): tile is Split<T>;
export declare function itemsOf<T>(tile: Tile<T> | null, into?: T[]): T[];
/**
 * The tree stays immutable, so the template re-renders only the changed path.
 */
export declare function without<T>(tile: Tile<T> | null, item: T): Tile<T> | null;
/**
 * Splits the tile of `target` in two, and puts `item` on the `zone` side.
 */
export declare function splitAt<T>(tile: Tile<T>, target: T, item: T, zone: Zone): Tile<T>;
/**
 * The split that has the tile of `item` as one of its two halves.
 */
export declare function parentOf<T>(tile: Tile<T> | null, item: T): Split<T> | undefined;
/**
 * Moves the tile of `item` to the `zone` side of the tile of `target`.
 */
export declare function move<T>(tile: Tile<T> | null, item: T, target: T, zone: Zone): Tile<T> | null;
/**
 * Moves the tile of `item` to the `zone` side of the whole tree,
 * where it takes the full width or height.
 * A tile that is already there stays, with the sizes of its splits.
 */
export declare function toEdge<T>(tile: Tile<T> | null, item: T, zone: Zone): Tile<T> | null;
/**
 * Turns the split that holds the tile of `item` a quarter turn clockwise.
 * The turned split is a new split, so `turned` can carry its sizes over.
 */
export declare function rotate<T>(tile: Tile<T> | null, item: T, turned: (from: Split<T>, to: Split<T>) => void): Tile<T> | null;
/**
 * The size of the tile of `item`, in a box of `width` by `height`,
 * when each split shares its space equally.
 * The handles between the halves do not count.
 */
export declare function shapeOf<T>(tile: Tile<T>, item: T, width: number, height: number): {
    width: number;
    height: number;
} | undefined;
/**
 * The tiles and their sizes, as JSON.
 * A window is the index of its item in `@tiles`.
 * A split has its orientation, and the sizes of its two halves in percent.
 */
export type WindowLayout = number | {
    orientation: Orientation;
    sizes: readonly [number, number];
    first: WindowLayout;
    second: WindowLayout;
};
export declare function save<T>(tile: Tile<T>, keyOf: (item: T) => number, sizesOf: (split: Split<T>) => [number, number]): WindowLayout;
/**
 * A saved layout can come from storage that an older version wrote,
 * so anything that is not a layout is no tile.
 * An index with no item is no tile, and the other half of its split takes its place.
 * A window has one tile, so in development, an index that comes twice is an error.
 */
export declare function restore<T>(saved: unknown, itemFor: (index: number) => T | undefined, setSizes: (split: Split<T>, sizes: [number, number]) => void): Tile<T> | null;
//# sourceMappingURL=tree.d.ts.map