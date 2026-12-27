import { trackedWeakMap } from "@ember/reactive/collections";

/**
 * What a tile drag needs from the `TileTree` that holds the tile.
 */
export interface TileHost {
  /**
   * Shows where the tile goes when the pointer is let go at `x`, `y`.
   */
  preview(item: unknown, x: number, y: number): void;
  drop(item: unknown, x: number, y: number): void;
  cancel(): void;

  /**
   * Whether the tile of `item` covers the whole container.
   */
  isMaximized(item: unknown): boolean;

  /**
   * Makes the tile of `item` cover the whole container, or puts it back in its place.
   */
  toggleMaximized(item: unknown): void;
}

export const SLOT_CLASS = "nvp__tile-tree__slot";

const slots = new WeakMap<Element, { host: TileHost; item: unknown }>();

/**
 * The container makes the slot of each window itself, not in a template.
 * A tree change moves the slot to its new tile, and the window in it
 * keeps its state, such as the text in a field.
 */
export function createSlot(host: TileHost, item: unknown) {
  const slot = document.createElement("div");

  slot.className = SLOT_CLASS;
  slots.set(slot, { host, item });

  return slot;
}

/**
 * Tracked, so that a window that changes its `@minWidth` or `@minHeight`
 * changes the minimums of its container.
 */
const asked = trackedWeakMap<HTMLElement, number>();
const askedMin = trackedWeakMap<HTMLElement, { width: number; height: number }>();

/**
 * A window renders before the container splits a tile for it,
 * so the container can read the size and the minimum size that the window asks for.
 */
export function askSize(
  slot: HTMLElement | undefined,
  size: number | undefined,
  minWidth: `${number}px` | undefined,
  minHeight: `${number}px` | undefined,
): undefined {
  if (!slot) return;

  if (size === undefined) asked.delete(slot);
  else asked.set(slot, size);

  if (minWidth === undefined && minHeight === undefined) askedMin.delete(slot);
  else askedMin.set(slot, { width: pixels(minWidth), height: pixels(minHeight) });
}

function pixels(length: `${number}px` | undefined): number {
  const px = length === undefined ? NaN : parseFloat(length);

  return Number.isFinite(px) ? px : 0;
}

/**
 * The container and the item of a slot.
 */
export const placeOf = (slot: HTMLElement | undefined) => (slot ? slots.get(slot) : undefined);

export const sizeAskedBy = (slot: HTMLElement) => asked.get(slot);

/**
 * In pixels.
 */
export const minSizeAskedBy = (slot: HTMLElement, orientation: "horizontal" | "vertical") =>
  askedMin.get(slot)?.[orientation === "horizontal" ? "width" : "height"];

/**
 * A window inside the body of a tiled window is not a tile.
 * It floats, as it does outside of a container.
 */
export function slotOf(node: Node): HTMLElement | undefined {
  const found = node.parentElement?.closest(`.nvp__window, .${SLOT_CLASS}`);

  return found instanceof HTMLElement && slots.has(found) ? found : undefined;
}

/**
 * The tile that holds an element of a tiled window.
 * A floating window renders in `<body>`, so it is in no tile.
 */
export function tileOf(element: Element) {
  const slot = element.closest(`.${SLOT_CLASS}`);
  const tile = slot instanceof HTMLElement ? slots.get(slot) : undefined;

  return slot instanceof HTMLElement && tile ? { slot, ...tile } : undefined;
}
