import type { Split, Tile, WindowLayout } from "./tree.ts";
export declare function writeLayout(storageKey: string, layout: WindowLayout | null): void;
/**
 * The tree of the saved layout, or else of `defaultLayout`, with the items of `tiles`.
 */
export declare function restoreLayout<T>(storageKey: string | undefined, defaultLayout: WindowLayout | undefined, tiles: readonly T[], setSizes: (split: Split<T>, sizes: [number, number]) => void): Tile<T> | null;
/**
 * The layout of `tree`, with each window as its index in `tiles`,
 * and the ids of the splits in it.
 */
export declare function layoutOf<T>(tree: Tile<T> | null, tiles: readonly T[], sizesOf: (split: Split<T>) => [number, number]): {
    layout: WindowLayout | null;
    splits: Set<number>;
};
/**
 * Many changes in one task, such as each panel of a new split,
 * run `save` once, after the render.
 */
export declare function batchSaves(save: () => void): () => void;
//# sourceMappingURL=layout-storage.d.ts.map