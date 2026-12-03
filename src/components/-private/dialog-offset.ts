/**
 * The `translate` of each dialog, in pixels.
 * A drag and a resize both change it, so they must read the same value.
 */
const offsets = new WeakMap<HTMLElement, { x: number; y: number }>();

export function offsetOf(dialog: HTMLElement) {
  return offsets.get(dialog) ?? { x: 0, y: 0 };
}

export function moveDialog(dialog: HTMLElement, x: number, y: number) {
  if (x === 0 && y === 0) {
    offsets.delete(dialog);
    dialog.style.translate = "";
  } else {
    offsets.set(dialog, { x, y });
    dialog.style.translate = `${x}px ${y}px`;
  }
}
