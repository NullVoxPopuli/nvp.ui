/**
 * What a tile drag needs from the `WindowContainer` that holds the tile.
 */
export interface TileHost {
    /**
     * Shows where the tile goes when the pointer is let go at `x`, `y`.
     */
    preview(item: unknown, x: number, y: number): void;
    drop(item: unknown, x: number, y: number): void;
    cancel(): void;
}
export declare const SLOT_CLASS = "nvp__window-container__slot";
/**
 * The container makes the slot of each window itself, not in a template.
 * A tree change moves the slot to its new tile, and the window in it
 * keeps its state, such as the text in a field.
 */
export declare function createSlot(host: TileHost, item: unknown): HTMLDivElement;
/**
 * A window renders before the container splits a tile for it,
 * so the container can read the size that the window asks for.
 */
export declare function askSize(slot: HTMLElement | undefined, size: number | undefined): undefined;
export declare const sizeAskedBy: (slot: HTMLElement) => number | undefined;
/**
 * A window inside the body of a tiled window is not a tile.
 * It floats, as it does outside of a container.
 */
export declare function slotOf(node: Node): HTMLElement | undefined;
/**
 * The tile that holds an element of a tiled window.
 * A floating window renders in `<body>`, so it is in no tile.
 */
export declare function tileOf(element: Element): {
    host: TileHost;
    item: unknown;
    slot: HTMLElement;
} | undefined;
//# sourceMappingURL=window-tiles.d.ts.map