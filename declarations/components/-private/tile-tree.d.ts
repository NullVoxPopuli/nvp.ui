/**
 * `horizontal` puts the two halves side by side, `vertical` stacks them.
 */
export type Orientation = "horizontal" | "vertical";
/**
 * The side of a tile that a new or moved tile takes.
 */
export type Zone = "left" | "right" | "top" | "bottom";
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
 * A window is the index of its item in `@windows`.
 * A split has its orientation, and the sizes of its two halves in percent.
 */
export type SavedLayout = number | {
    orientation: Orientation;
    sizes: [number, number];
    first: SavedLayout;
    second: SavedLayout;
};
export declare function save<T>(tile: Tile<T>, keyOf: (item: T) => number, sizesOf: (split: Split<T>) => [number, number]): SavedLayout;
/**
 * A saved layout can come from storage that an older version wrote,
 * so anything that is not a layout is no tile.
 * An index with no item is no tile, and the other half of its split takes its place.
 */
export declare function restore<T>(saved: unknown, itemFor: (index: number) => T | undefined, setSizes: (split: Split<T>, sizes: [number, number]) => void): Tile<T> | null;
//# sourceMappingURL=tile-tree.d.ts.map