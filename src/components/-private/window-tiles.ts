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
  /**
   * Whether the first render of the container is over.
   */
  readonly rendered: boolean;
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

const asked = new WeakMap<HTMLElement, number>();

/**
 * A window renders before the container splits a tile for it,
 * so the container can read the size that the window asks for.
 */
export function askSize(slot: HTMLElement | undefined, size: number | undefined): undefined {
  if (!slot) return;

  if (size === undefined) asked.delete(slot);
  else asked.set(slot, size);
}

export const sizeAskedBy = (slot: HTMLElement) => asked.get(slot);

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
