/**
 * What a tile drag needs from the `WindowContainer` that holds the tile.
 */

const SLOT_CLASS = "nvp__window-container__slot";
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
const asked = new WeakMap();

/**
 * A window renders before the container splits a tile for it,
 * so the container can read the size that the window asks for.
 */
function askSize(slot, size) {
  if (!slot) return;
  if (size === undefined) asked.delete(slot);else asked.set(slot, size);
}
const sizeAskedBy = slot => asked.get(slot);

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

export { SLOT_CLASS, askSize, createSlot, sizeAskedBy, slotOf, tileOf };
//# sourceMappingURL=window-tiles.js.map
