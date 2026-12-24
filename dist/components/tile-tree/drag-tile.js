import { modifier } from 'ember-modifier';
import { tileOf } from '../-private/window-tiles.js';

/**
 * A press on a control in the title bar is a click on that control.
 */
const CONTROLS = "a, button, input, select, textarea, [tabindex]";

/**
 * A press that moves less than this, in pixels, is a click, not a drag.
 */
const THRESHOLD = 4;

/**
 * Moves the tile of a tiled window when a pointer drags its title bar
 * and lets go over another tile.
 * Escape stops the drag, and the tile stays where it was.
 */
const dragTile = modifier(handle => {
  const tiled = handle.closest(".nvp__window");
  const tile = tiled ? tileOf(tiled) : undefined;
  if (!tiled || !tile) return;
  let drag;
  const stop = () => {
    if (drag && handle.hasPointerCapture(drag.pointerId)) {
      handle.releasePointerCapture(drag.pointerId);
    }
    drag = undefined;
    tiled.removeAttribute("data-dragging");
    document.removeEventListener("keydown", escape, {
      capture: true
    });
  };
  const escape = event => {
    if (event.key !== "Escape") return;

    /**
     * The window must not get this Escape, or it closes.
     */
    event.preventDefault();
    event.stopPropagation();
    tile.host.cancel();
    stop();
  };
  const start = event => {
    if (event.button !== 0) return;
    if (event.target.closest(CONTROLS)) return;
    event.preventDefault();
    handle.setPointerCapture(event.pointerId);
    drag = {
      pointerId: event.pointerId,
      startX: event.clientX,
      startY: event.clientY,
      moving: false
    };
    document.addEventListener("keydown", escape, {
      capture: true
    });
  };
  const move = event => {
    if (!drag || event.pointerId !== drag.pointerId) return;
    if (!drag.moving) {
      const distance = Math.hypot(event.clientX - drag.startX, event.clientY - drag.startY);
      if (distance < THRESHOLD) return;
      drag.moving = true;
      tiled.setAttribute("data-dragging", "");
    }
    tile.host.preview(tile.item, event.clientX, event.clientY);
  };
  const end = event => {
    if (!drag || event.pointerId !== drag.pointerId) return;
    if (drag.moving) tile.host.drop(tile.item, event.clientX, event.clientY);
    stop();
  };
  const cancel = event => {
    if (!drag || event.pointerId !== drag.pointerId) return;
    tile.host.cancel();
    stop();
  };
  handle.addEventListener("pointerdown", start);
  handle.addEventListener("pointermove", move);
  handle.addEventListener("pointerup", end);
  handle.addEventListener("pointercancel", cancel);
  return () => {
    handle.removeEventListener("pointerdown", start);
    handle.removeEventListener("pointermove", move);
    handle.removeEventListener("pointerup", end);
    handle.removeEventListener("pointercancel", cancel);
    if (drag?.moving) tile.host.cancel();
    stop();
  };
});

export { dragTile };
//# sourceMappingURL=drag-tile.js.map
