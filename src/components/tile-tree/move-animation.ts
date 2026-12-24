import { renderSettled } from "@ember/renderer";
import { buildWaiter } from "@ember/test-waiters";

import { durationScale, reducedMotion, scaleOf } from "../-private/animations.ts";

/**
 * Tests wait for the windows to reach their new tiles.
 */
const moving = buildWaiter("nvp.ui:tile-tree-move");

const MOVE = { duration: 200, easing: "cubic-bezier(0.2, 0, 0, 1)" };

/**
 * What the animation needs from the container.
 */
export interface MoveHost {
  /**
   * The container, while it is on the page and not destroyed.
   */
  element(): HTMLElement | undefined;
  slots(): Iterable<HTMLElement>;

  /**
   * The slot of the window with the focus, such as the one that a drag moved.
   */
  active(): HTMLElement | undefined;
}

/**
 * Each window flies from where it was before a change to its new tile.
 */
export class MoveAnimation {
  #host: MoveHost;

  /**
   * Where each window was before the tree changed, as on the screen.
   */
  #before: Map<HTMLElement, DOMRect> | undefined;

  /**
   * Only the last move ends the overflow of the splits.
   */
  #lastMove = 0;

  constructor(host: MoveHost) {
    this.#host = host;
  }

  /**
   * In a render: measures the windows before the render moves them,
   * and animates each from there to its new tile after it.
   */
  queue() {
    if (this.#before) return;

    const before = this.#measure();

    this.#before = before;

    const token = moving.beginAsync();

    queueMicrotask(() => {
      this.#before = undefined;

      void this.#move(before).finally(() => moving.endAsync(token));
    });
  }

  /**
   * In an event, such as a click: `change` changes the page in the next render,
   * and the move waits for that render.
   */
  afterRender(change: () => void) {
    const before = this.#measure();
    const token = moving.beginAsync();

    change();

    void renderSettled()
      .then(() => this.#move(before))
      .finally(() => moving.endAsync(token));
  }

  #measure() {
    const before = new Map<HTMLElement, DOMRect>();

    for (const slot of this.#host.slots()) {
      if (!slot.isConnected) continue;

      before.set(slot, slot.getBoundingClientRect());
    }

    return before;
  }

  async #move(before: Map<HTMLElement, DOMRect>) {
    const element = this.#host.element();

    if (!element) return;

    const speed = durationScale(element);

    if (reducedMotion() || speed === 0) return;

    const scale = scaleOf(element);
    const timing = { ...MOVE, duration: MOVE.duration * speed };
    const animations: Animation[] = [];
    const run = ++this.#lastMove;
    const active = this.#host.active();

    for (const slot of this.#host.slots()) {
      if (!slot.isConnected) continue;

      /**
       * A window that moves again before it arrives starts from where it is now,
       * which `before` measured with the old animation on.
       */
      for (const running of slot.getAnimations()) running.cancel();

      /**
       * The window with the focus, such as the one that a drag moved, flies on top.
       */
      slot.toggleAttribute("data-moving", slot === active);

      const first = before.get(slot);
      const last = slot.getBoundingClientRect();

      if (!first) {
        animations.push(
          slot.animate(
            [
              { opacity: 0, transform: "scale(0.96)" },
              { opacity: 1, transform: "none" },
            ],
            timing,
          ),
        );
        continue;
      }

      const x = (first.left - last.left) / scale;
      const y = (first.top - last.top) / scale;

      if (
        Math.abs(x) < 1 &&
        Math.abs(y) < 1 &&
        Math.abs(first.width - last.width) < 1 &&
        Math.abs(first.height - last.height) < 1
      ) {
        continue;
      }

      /**
       * The size changes, not the scale, so that the text is not stretched.
       * The content lays out on each frame, as in a resize, so that each scrollbar
       * in the window stays at its edge.
       *
       * Margins move the window, not a transform. A transform puts it between two pixels,
       * and its edges blur, so an edge that stays in place seems to shake.
       * A box with a width keeps its start edge, which is on the right in right-to-left text.
       */
      const rtl = getComputedStyle(slot).direction === "rtl";
      const side = rtl ? "marginRight" : "marginLeft";
      const shift = rtl ? (last.right - first.right) / scale : x;
      const animation = slot.animate(
        [
          {
            [side]: `${shift}px`,
            marginTop: `${y}px`,
            width: `${first.width / scale}px`,
            height: `${first.height / scale}px`,
          },
          {
            [side]: "0px",
            marginTop: "0px",
            width: `${last.width / scale}px`,
            height: `${last.height / scale}px`,
          },
        ],
        timing,
      );

      animations.push(animation);
    }

    if (animations.length === 0) return;

    /**
     * The splits and panels clip, and a window flies over them to its tile.
     */
    element.dataset["moving"] = "";

    await Promise.allSettled(animations.map((animation) => animation.finished));

    if (run === this.#lastMove) delete element.dataset["moving"];
  }
}
