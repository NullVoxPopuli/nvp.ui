/**
 * The `translate` of each dialog, in pixels.
 * A drag and a resize both change it, so they must read the same value.
 */
const offsets = new WeakMap();
function offsetOf(dialog) {
  return offsets.get(dialog) ?? {
    x: 0,
    y: 0
  };
}
function moveDialog(dialog, x, y) {
  if (x === 0 && y === 0) {
    offsets.delete(dialog);
    dialog.style.translate = "";
  } else {
    offsets.set(dialog, {
      x,
      y
    });
    dialog.style.translate = `${x}px ${y}px`;
  }
}

export { moveDialog, offsetOf };
//# sourceMappingURL=dialog-offset.js.map
