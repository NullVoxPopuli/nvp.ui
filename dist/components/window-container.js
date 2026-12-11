import "./window-container.css"
import '../variables-goOgJf2v.js';
import Component from '@glimmer/component';
import { tracked, cached } from '@glimmer/tracking';
import { isDestroying } from '@ember/destroyable';
import { buildWaiter } from '@ember/test-waiters';
import { modifier } from 'ember-modifier';
import { Handle, Panel, Resizable } from 'ember-primitives/components/resizable';
import { itemsOf, without, restore, save, shapeOf, splitAt, parentOf, isSplit, move } from './-private/tile-tree.js';
import { sizeAskedBy, createSlot, tileOf } from './-private/window-tiles.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';
import { g, i, n } from 'decorator-transforms/runtime';

;

/**
 * Tests wait for the layout to go out.
 */
const saving = buildWaiter("nvp.ui:window-container-layout");
/**
 * In percent of the split, so that a drag on a handle cannot hide a tile.
 */
const MIN_SIZE = 10;
/**
 * Tests wait for the windows to reach their new tiles.
 */
const moving = buildWaiter("nvp.ui:window-container-move");
const MOVE = {
  duration: 200,
  easing: "cubic-bezier(0.2, 0, 0, 1)"
};
/**
 * The body of the window in a slot, and not of a window inside it.
 */
const bodyOf = slot => slot.querySelector(":scope > .nvp__window > .nvp__window__body");
/**
 * While a window changes size, its body keeps the larger of the two sizes,
 * and the window clips it. The text in it does not wrap again on each frame.
 */
function holdSize(body, width, height) {
  body.style.boxSizing = "border-box";
  body.style.flex = "none";
  body.style.width = `${width}px`;
  body.style.height = `${height}px`;
}
function releaseSize(body) {
  for (const property of ["box-sizing", "flex", "width", "height"]) {
    body.style.removeProperty(property);
  }
}
/**
 * The aspect of a container that is not on the page yet.
 */
const DEFAULT_SHAPE = {
  width: 16,
  height: 9
};
/**
 * Glint does not narrow a union with a type guard in a template.
 */
const splitOf = tile => isSplit(tile) ? tile : undefined;
const itemOf = tile => isSplit(tile) ? undefined : tile.item;
/**
 * What the tiles need from their container.
 * The container has a type parameter, and the tiles do not need it.
 */

/**
 * The slot of a window stays the same when its tile moves.
 * Only the tile around it changes.
 */
const hostSlot = modifier((host, [slot, container]) => {
  host.append(slot);
  container.restoreFocus(slot);
  return () => {
    if (slot.parentElement === host) slot.remove();
  };
});
const TileView = setComponentTemplate(precompileTemplate("{{#let (splitOf @tile) as |split|}}\n  {{#if split}}\n    {{!-- A new id is a new split. It gets new panels, with its own sizes. --}}\n    {{#each (array split) key=\"id\" as |current|}}\n      <Resizable class=\"nvp__window-container__split\" @orientation={{current.orientation}} @onLayoutChange={{fn @container.sizesChanged current}}>\n        <Panel class=\"nvp__window-container__panel\" @minSize={{MIN_SIZE}} @size={{@container.sizeOf current 0}}>\n          <TileView @tile={{current.first}} @container={{@container}} />\n        </Panel>\n        <Handle class=\"nvp__window-container__handle\" aria-label={{@container.resizeLabel}} />\n        <Panel class=\"nvp__window-container__panel\" @minSize={{MIN_SIZE}} @size={{@container.sizeOf current 1}}>\n          <TileView @tile={{current.second}} @container={{@container}} />\n        </Panel>\n      </Resizable>\n    {{/each}}\n  {{else}}\n    <div class=\"nvp__window-container__tile\" {{hostSlot (@container.slotFor (itemOf @tile)) @container}}></div>\n  {{/if}}\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    splitOf,
    Resizable,
    Panel,
    MIN_SIZE,
    TileView,
    Handle,
    hostSlot,
    itemOf
  })
}), templateOnly());
/**
 * Tiles the windows in it, as a tiling window manager does.
 *
 * Each window fills a tile of a tree of splits.
 * A drag on a handle between two tiles resizes them.
 * A drag on the title bar of a window, onto another tile,
 * moves the window to the side of that tile that is nearest to the pointer.
 */
class WindowContainer extends Component {
  static {
    g(this.prototype, "arranged", [tracked]);
  }
  #arranged = (i(this, "arranged"), void 0);
  /**
  * The tree after the last move of a tile.
  * New and removed windows change the tree from there.
  */
  /**
  * Not tracked: the tree changes from what the last render showed,
  * and the window that last had the focus does not change the page.
  */
  #shown = {
    arranged: undefined,
    tree: null,
    active: undefined,
    restored: false
  };
  /**
  * The sizes of the halves of each split, by its id, in percent.
  * The panels keep the sizes on the page. These are for `@storageKey`,
  * and for a split that renders again, such as after a move.
  */
  #sizes = new Map();
  #slots = new Map();
  #focused = new WeakMap();
  #element;
  #drop;
  get resizeLabel() {
    return this.args.resizeLabel ?? "Resize windows";
  }
  /**
  * The tree has a tile for each window, and only those.
  * It changes from the tree of the last render, so a new window
  * does not move the tiles that are already on the page.
  */
  get tree() {
    const shown = this.#shown;
    const arranged = this.arranged;
    let tree = arranged === shown.arranged ? shown.tree : arranged ?? null;
    const windows = new Set(this.args.windows);
    if (!shown.restored) {
      shown.restored = true;
      tree = this.#restore();
    }
    for (const item of itemsOf(tree)) {
      if (windows.has(item)) continue;
      tree = without(tree, item);
      this.#slots.delete(item);
    }
    const placed = new Set(itemsOf(tree));
    for (const item of windows) {
      if (placed.has(item)) continue;
      tree = tree ? this.#split(tree, item) : {
        item
      };
      /**
      * The new window gets the focus, so the next one splits it.
      */
      shown.active = item;
    }
    if (tree !== shown.tree) {
      this.#queueSave();
      /**
      * The first tree has no tiles on the page to move from.
      */
      if (shown.tree) this.#queueMove();
    }
    shown.arranged = arranged;
    shown.tree = tree;
    return tree;
  }
  static {
    n(this.prototype, "tree", [cached]);
  }
  #restore() {
    const {
      storageKey,
      windows
    } = this.args;
    if (!storageKey) return null;
    let saved;
    try {
      saved = JSON.parse(localStorage.getItem(storageKey) ?? "null");
    } catch {
      /**
      * Storage can be blocked, as in a private window, or hold other text.
      */
      return null;
    }
    return restore(saved, index => windows[index], (split, sizes) => this.#sizes.set(split.id, sizes));
  }
  /**
  * Where each window was before the tree changed, as on the screen.
  */
  #before;
  /**
  * Only the last move ends the overflow of the splits.
  */
  #lastMove = 0;
  /**
  * Measures the windows before the render moves them,
  * and animates each from there to its new tile after it.
  */
  #queueMove() {
    if (this.#before) return;
    const before = new Map();
    for (const slot of this.#slots.values()) {
      if (!slot.isConnected) continue;
      before.set(slot, {
        slot: slot.getBoundingClientRect(),
        body: bodyOf(slot)?.getBoundingClientRect()
      });
    }
    this.#before = before;
    const token = moving.beginAsync();
    queueMicrotask(() => {
      this.#before = undefined;
      void this.#move(before).finally(() => moving.endAsync(token));
    });
  }
  async #move(before) {
    const element = this.#element;
    if (!element || isDestroying(this)) return;
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    /**
    * The box of the container can be scaled, as in a test.
    * A transform is in the pixels of the slot.
    */
    const scale = element.getBoundingClientRect().width / element.offsetWidth || 1;
    const animations = [];
    const run = ++this.#lastMove;
    const active = this.#slots.get(this.#shown.active);
    for (const slot of this.#slots.values()) {
      if (!slot.isConnected) continue;
      /**
      * A window that moves again before it arrives starts from where it is now,
      * which `before` measured with the old animation on.
      */
      for (const running of slot.getAnimations()) running.cancel();
      const body = bodyOf(slot);
      if (body) releaseSize(body);
      /**
      * The window with the focus, such as the one that a drag moved, flies on top.
      */
      slot.toggleAttribute("data-moving", slot === active);
      const first = before.get(slot)?.slot;
      const last = slot.getBoundingClientRect();
      if (!first) {
        animations.push(slot.animate([{
          opacity: 0,
          transform: "scale(0.96)"
        }, {
          opacity: 1,
          transform: "none"
        }], MOVE));
        continue;
      }
      const x = (first.left - last.left) / scale;
      const y = (first.top - last.top) / scale;
      if (Math.abs(x) < 1 && Math.abs(y) < 1 && Math.abs(first.width - last.width) < 1 && Math.abs(first.height - last.height) < 1) {
        continue;
      }
      const was = before.get(slot)?.body;
      if (body && was) {
        const now = body.getBoundingClientRect();
        holdSize(body, Math.max(was.width, now.width) / scale, Math.max(was.height, now.height) / scale);
      }
      /**
      * The size changes, not the scale, so that the text is not stretched.
      */
      const animation = slot.animate([{
        transform: `translate(${x}px, ${y}px)`,
        width: `${first.width / scale}px`,
        height: `${first.height / scale}px`
      }, {
        transform: "none",
        width: `${last.width / scale}px`,
        height: `${last.height / scale}px`
      }], MOVE);
      /**
      * A pending animation does not apply to the next frame,
      * and the window would show its new tile for that frame.
      */
      animation.startTime = document.timeline.currentTime;
      if (body) {
        void animation.finished.then(() => releaseSize(body), () => {});
      }
      animations.push(animation);
    }
    if (animations.length === 0) return;
    /**
    * The splits and panels clip, and a window flies over them to its tile.
    */
    element.dataset["moving"] = "";
    await Promise.allSettled(animations.map(animation => animation.finished));
    if (run === this.#lastMove) delete element.dataset["moving"];
  }
  #saveQueued = false;
  /**
  * Many changes in one task, such as each panel of a new split,
  * send the layout out once, after the render.
  */
  #queueSave() {
    if (this.#saveQueued) return;
    this.#saveQueued = true;
    const token = saving.beginAsync();
    queueMicrotask(() => {
      this.#saveQueued = false;
      try {
        this.#save();
      } finally {
        saving.endAsync(token);
      }
    });
  }
  #save() {
    const {
      storageKey,
      windows
    } = this.args;
    if (!storageKey || isDestroying(this)) return;
    const indexes = new Map();
    windows.forEach((item, index) => indexes.set(item, index));
    const tree = this.#shown.tree;
    const live = new Set();
    const layout = tree ? save(tree, item => indexes.get(item) ?? -1, split => {
      live.add(split.id);
      return this.#sizes.get(split.id) ?? [50, 50];
    }) : null;
    for (const id of this.#sizes.keys()) {
      if (!live.has(id)) this.#sizes.delete(id);
    }
    try {
      if (layout === null) localStorage.removeItem(storageKey);else localStorage.setItem(storageKey, JSON.stringify(layout));
    } catch {
      /**
      * Storage can be blocked or full. The tiles still work.
      */}
  }
  sizeOf = (split, half) => this.#sizes.get(split.id)?.[half];
  sizesChanged = (split, sizes) => {
    const [first, second] = sizes;
    if (first === undefined || second === undefined) return;
    this.#sizes.set(split.id, [first, second]);
    this.#queueSave();
  };
  /**
  * The tile that last had the focus splits along its longer side.
  */
  #split(tree, item) {
    const items = itemsOf(tree);
    const target = items.includes(this.#shown.active) ? this.#shown.active : items.at(-1);
    const slot = this.#slots.get(target);
    const box = this.#element?.getBoundingClientRect() ?? DEFAULT_SHAPE;
    const measured = slot?.isConnected ? slot.getBoundingClientRect() : undefined;
    const shape = measured && measured.width > 0 ? measured : shapeOf(tree, target, box.width || DEFAULT_SHAPE.width, box.height || DEFAULT_SHAPE.height) ?? DEFAULT_SHAPE;
    const zone = shape.width >= shape.height ? "right" : "bottom";
    const split = splitAt(tree, target, item, zone);
    this.#askSize(split, item);
    return split;
  }
  /**
  * A window that gets a new split, as a new or a moved window,
  * gets the `@size` that it asks for, and the other half gets the rest.
  * Each half keeps `MIN_SIZE`.
  */
  #askSize(tree, item) {
    const slot = this.#slots.get(item);
    const asked = slot ? sizeAskedBy(slot) : undefined;
    const split = parentOf(tree, item);
    if (asked === undefined || !split) return;
    const size = Math.min(Math.max(asked, MIN_SIZE), 100 - MIN_SIZE);
    const first = !isSplit(split.first) && split.first.item === item;
    this.#sizes.set(split.id, first ? [size, 100 - size] : [100 - size, size]);
  }
  slotFor = item => {
    let slot = this.#slots.get(item);
    if (!slot) {
      slot = createSlot(this, item);
      this.#slots.set(item, slot);
    }
    return slot;
  };
  /**
  * A tile that moves takes its slot out of the page for a moment,
  * and the focus in it goes to `<body>`. This puts the focus back.
  */
  restoreFocus(slot) {
    const focused = this.#focused.get(slot);
    const active = document.activeElement;
    if (!focused || !slot.contains(focused)) return;
    if (active && active !== document.body) return;
    focused.focus({
      preventScroll: true
    });
  }
  #itemOf(target) {
    if (!(target instanceof Element)) return;
    const tile = tileOf(target);
    return tile?.host === this ? tile : undefined;
  }
  attach = modifier(element => {
    this.#element = element;
    const focusIn = event => {
      const found = this.#itemOf(event.target);
      if (!found || !(event.target instanceof HTMLElement)) return;
      this.#shown.active = found.item;
      this.#focused.set(found.slot, event.target);
    };
    const press = event => {
      const found = this.#itemOf(event.target);
      if (found) this.#shown.active = found.item;
    };
    element.addEventListener("focusin", focusIn);
    element.addEventListener("pointerdown", press, {
      capture: true
    });
    return () => {
      element.removeEventListener("focusin", focusIn);
      element.removeEventListener("pointerdown", press, {
        capture: true
      });
      this.#element = undefined;
    };
  });
  attachDrop = modifier(element => {
    this.#drop = element;
    return () => {
      this.#drop = undefined;
    };
  });
  /**
  * The tile under the pointer, other than the one that moves,
  * and the side of it that is nearest to the pointer.
  * The sides count in parts of the width and the height,
  * so a long tile has four sides of equal reach.
  */
  #targetAt(moving, x, y) {
    for (const [item, slot] of this.#slots) {
      if (item === moving || !slot.isConnected) continue;
      const rect = slot.getBoundingClientRect();
      if (x < rect.left || x > rect.right || y < rect.top || y > rect.bottom) continue;
      const reach = [["left", (x - rect.left) / rect.width], ["right", (rect.right - x) / rect.width], ["top", (y - rect.top) / rect.height], ["bottom", (rect.bottom - y) / rect.height]];
      const [zone] = reach.reduce((nearest, each) => each[1] < nearest[1] ? each : nearest);
      return {
        item,
        zone,
        rect
      };
    }
  }
  preview(item, x, y) {
    const drop = this.#drop;
    const element = this.#element;
    const target = this.#targetAt(item, x, y);
    if (!drop || !element) return;
    if (!target) {
      drop.hidden = true;
      return;
    }
    /**
    * The box of the container can be scaled, as in a test.
    * The styles of the preview are in its own pixels.
    */
    const box = element.getBoundingClientRect();
    const scale = box.width / element.offsetWidth || 1;
    const {
      rect,
      zone
    } = target;
    const half = {
      left: zone === "right" ? rect.left + rect.width / 2 : rect.left,
      top: zone === "bottom" ? rect.top + rect.height / 2 : rect.top,
      width: zone === "left" || zone === "right" ? rect.width / 2 : rect.width,
      height: zone === "top" || zone === "bottom" ? rect.height / 2 : rect.height
    };
    drop.style.left = `${(half.left - box.left) / scale - element.clientLeft}px`;
    drop.style.top = `${(half.top - box.top) / scale - element.clientTop}px`;
    drop.style.width = `${half.width / scale}px`;
    drop.style.height = `${half.height / scale}px`;
    drop.dataset["zone"] = zone;
    drop.hidden = false;
  }
  drop(item, x, y) {
    const target = this.#targetAt(item, x, y);
    this.cancel();
    if (!target) return;
    this.#shown.active = item;
    this.arranged = move(this.#shown.tree, item, target.item, target.zone);
    this.#askSize(this.arranged, item);
  }
  cancel() {
    if (this.#drop) this.#drop.hidden = true;
  }
  static {
    setComponentTemplate(precompileTemplate("{{!-- The windows render first, so the tree knows the @size that each one asks for. --}}\n{{#each @windows as |item|}}\n  {{#in-element (this.slotFor item) insertBefore=null}}\n    {{yield item}}\n  {{/in-element}}\n{{/each}}\n\n<div class=\"nvp__window-container\" {{this.attach}} ...attributes>\n  {{#if this.tree}}\n    <TileView @tile={{this.tree}} @container={{this}} />\n  {{/if}}\n\n  <div class=\"nvp__window-container__drop\" hidden {{this.attachDrop}}></div>\n</div>", {
      strictMode: true,
      scope: () => ({
        TileView
      })
    }), this);
  }
}

export { WindowContainer };
//# sourceMappingURL=window-container.js.map
