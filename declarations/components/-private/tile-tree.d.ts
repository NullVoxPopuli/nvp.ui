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
//# sourceMappingURL=tile-tree.d.ts.map