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

export const SLOT_CLASS = "nvp__window-container__slot";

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
