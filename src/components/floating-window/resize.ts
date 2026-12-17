import { modifier } from "ember-modifier";

import { moveDialog, offsetOf } from "../-private/dialog-offset.ts";

/**
 * An edge, or a corner as two edges, such as `"top left"`.
 */
export type ResizeEdge =
  | "top"
  | "right"
  | "bottom"
  | "left"
  | "top left"
  | "top right"
  | "bottom right"
  | "bottom left";

interface Signature {
  Element: HTMLElement;
  Args: {
    Positional: [edge: ResizeEdge];
  };
}

function clamp(value: number, low: number, high: number) {
  return Math.max(low, Math.min(value, high));
}

/**
 * The handle that shows its highlight. A page has one mouse, so at most one.
 *
 * CSS `:hover` can stay on a handle after a drag with pointer capture,
 * and Firefox can skip the `pointerleave` after a capture.
 * So a lit handle watches the pointer on the whole document instead.
 */
let litHandle: HTMLElement | undefined;

function light(handle: HTMLElement | undefined) {
  if (litHandle === handle) return;

  litHandle?.removeAttribute("data-lit");
  litHandle = handle;

  if (handle) {
    handle.setAttribute("data-lit", "");
    document.addEventListener("pointermove", watch, { passive: true });
    document.addEventListener("pointerout", watch, { passive: true });
  } else {
    document.removeEventListener("pointermove", watch);
    document.removeEventListener("pointerout", watch);
  }
}

/**
 * A `pointerout` with no `relatedTarget` means that the pointer left the page.
 */
function watch(event: PointerEvent) {
  if (!litHandle || litHandle.hasAttribute("data-resizing")) return;

  const away = event.type === "pointerout" ? !event.relatedTarget : event.target !== litHandle;

  if (away) light(undefined);
}

/**
 * A pointer drag on the element moves one edge or corner
 * of the `<dialog>` that holds the element.
 * The opposite edges stay where they are, and the dialog stays in the viewport.
 *
 * The size is an inline `width` and `height`.
 * The browser keeps the dialog centered, so each move also corrects the `translate`.
 * Closing the dialog removes the size: the next open starts at the default size.
 */
export const resizeDialog = modifier<Signature>((handle, [edge]) => {
  const dialog = handle.closest("dialog");

  if (!dialog) return;

  const sides = new Set(edge.split(" "));

  let resize:
    | {
        pointerId: number;
        startX: number;
        startY: number;
        rect: DOMRect;
        minWidth: number;
        minHeight: number;
      }
    | undefined;

  const start = (event: PointerEvent) => {
    if (event.button !== 0) return;

    const style = getComputedStyle(dialog);

    resize = {
      pointerId: event.pointerId,
      startX: event.clientX,
      startY: event.clientY,
      rect: dialog.getBoundingClientRect(),
      minWidth: parseFloat(style.minWidth) || 0,
      minHeight: parseFloat(style.minHeight) || 0,
    };

    /**
     * No text selection while the pointer moves.
     */
    event.preventDefault();
    handle.setPointerCapture(event.pointerId);
    handle.setAttribute("data-resizing", "");
    dialog.setAttribute("data-resizing", "");
    light(handle);
  };

  const hover = (event: PointerEvent) => {
    if (event.pointerType === "touch" || litHandle?.hasAttribute("data-resizing")) return;

    light(handle);
  };

  const move = (event: PointerEvent) => {
    if (!resize) {
      hover(event);

      return;
    }

    if (event.pointerId !== resize.pointerId) return;

    const { rect, minWidth, minHeight } = resize;
    const dx = event.clientX - resize.startX;
    const dy = event.clientY - resize.startY;
    const width = document.documentElement.clientWidth;
    const height = document.documentElement.clientHeight;

    let { left, right, top, bottom } = rect;

    if (sides.has("left")) left = clamp(left + dx, 0, right - minWidth);
    if (sides.has("right")) right = clamp(right + dx, left + minWidth, width);
    if (sides.has("top")) top = clamp(top + dy, 0, bottom - minHeight);
    if (sides.has("bottom")) bottom = clamp(bottom + dy, top + minHeight, height);

    dialog.setAttribute("data-resized", "");
    dialog.style.width = `${right - left}px`;
    dialog.style.height = `${bottom - top}px`;

    /**
     * The new size moves the centered dialog.
     * One measure finds how far, and the offset moves it back.
     */
    const now = dialog.getBoundingClientRect();
    const offset = offsetOf(dialog);

    moveDialog(dialog, offset.x + left - now.left, offset.y + top - now.top);
  };

  const end = (event: PointerEvent) => {
    if (!resize || event.pointerId !== resize.pointerId) return;

    resize = undefined;

    if (handle.hasPointerCapture(event.pointerId)) {
      handle.releasePointerCapture(event.pointerId);
    }

    handle.removeAttribute("data-resizing");
    dialog.removeAttribute("data-resizing");

    /**
     * The pointer can end the drag away from the handle.
     * A finger has no hover, so nothing stays lit after it lifts.
     */
    const under = document.elementFromPoint(event.clientX, event.clientY);
    const next =
      event.pointerType !== "touch" && under?.matches(".nvp__window__resize") ? under : undefined;

    light(next instanceof HTMLElement ? next : undefined);
  };

  const reset = () => {
    resize = undefined;
    handle.removeAttribute("data-resizing");
    dialog.removeAttribute("data-resizing");
    dialog.removeAttribute("data-resized");
    if (litHandle === handle) light(undefined);
    dialog.style.width = "";
    dialog.style.height = "";
  };

  handle.addEventListener("pointerdown", start);
  handle.addEventListener("pointermove", move);
  handle.addEventListener("pointerup", end);
  handle.addEventListener("pointercancel", end);
  handle.addEventListener("lostpointercapture", end);
  handle.addEventListener("pointerover", hover);
  dialog.addEventListener("close", reset);

  return () => {
    handle.removeEventListener("pointerdown", start);
    handle.removeEventListener("pointermove", move);
    handle.removeEventListener("pointerup", end);
    handle.removeEventListener("pointercancel", end);
    handle.removeEventListener("lostpointercapture", end);
    handle.removeEventListener("pointerover", hover);
    dialog.removeEventListener("close", reset);
    reset();
  };
});
