import { trackedWeakMap } from '@ember/reactive/collections';

/**
 * What a tile drag needs from the `TileTree` that holds the tile.
 */

const SLOT_CLASS = "nvp__tile-tree__slot";
const slots = new WeakMap();

/**
 * The container makes the slot of each window itself, not in a template.
 * A tree change moves the slot to its new tile, and the window in it
 * keeps its state, such as the text in a field.
 */
function createSlot(host, item) {
  const slot = document.createElement("div");
  slot.className = SLOT_CLASS;
  slots.set(slot, {
    host,
    item
  });
  return slot;
}

/**
 * Tracked, so that a window that changes its `@minWidth` or `@minHeight`
 * changes the minimums of its container.
 */
const asked = trackedWeakMap();
const askedMin = trackedWeakMap();

/**
 * A window renders before the container splits a tile for it,
 * so the container can read the size and the minimum size that the window asks for.
 */
function askSize(slot, size, minWidth, minHeight) {
  if (!slot) return;
  if (size === undefined) asked.delete(slot);else asked.set(slot, size);
  if (minWidth === undefined && minHeight === undefined) askedMin.delete(slot);else askedMin.set(slot, {
    width: pixels(minWidth),
    height: pixels(minHeight)
  });
}
function pixels(length) {
  const px = length === undefined ? NaN : parseFloat(length);
  return Number.isFinite(px) ? px : 0;
}

/**
 * The container and the item of a slot.
 */
const placeOf = slot => slot ? slots.get(slot) : undefined;
const sizeAskedBy = slot => asked.get(slot);

/**
 * In pixels.
 */
const minSizeAskedBy = (slot, orientation) => askedMin.get(slot)?.[orientation === "horizontal" ? "width" : "height"];

/**
 * A window inside the body of a tiled window is not a tile.
 * It floats, as it does outside of a container.
 */
function slotOf(node) {
  const found = node.parentElement?.closest(`.nvp__window, .${SLOT_CLASS}`);
  return found instanceof HTMLElement && slots.has(found) ? found : undefined;
}

/**
 * The tile that holds an element of a tiled window.
 * A floating window renders in `<body>`, so it is in no tile.
 */
function tileOf(element) {
  const slot = element.closest(`.${SLOT_CLASS}`);
  const tile = slot instanceof HTMLElement ? slots.get(slot) : undefined;
  return slot instanceof HTMLElement && tile ? {
    slot,
    ...tile
  } : undefined;
}

export { SLOT_CLASS, askSize, createSlot, minSizeAskedBy, placeOf, sizeAskedBy, slotOf, tileOf };
//# sourceMappingURL=window-tiles.js.map
