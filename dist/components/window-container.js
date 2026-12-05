import "./window-container.css"
import '../variables-goOgJf2v.js';
import Component from '@glimmer/component';
import { tracked, cached } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import { Handle, Panel, Resizable } from 'ember-primitives/components/resizable';
import { itemsOf, without, shapeOf, splitAt, move, isSplit } from './-private/tile-tree.js';
import { createSlot, tileOf } from './-private/window-tiles.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';
import { g, i, n } from 'decorator-transforms/runtime';

;

/**
 * In percent of the split, so that a drag on a handle cannot hide a tile.
 */
const MIN_SIZE = 10;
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
const TileView = setComponentTemplate(precompileTemplate("{{#let (splitOf @tile) as |split|}}\n  {{#if split}}\n    <Resizable class=\"nvp__window-container__split\" @orientation={{split.orientation}}>\n      <Panel class=\"nvp__window-container__panel\" @minSize={{MIN_SIZE}}>\n        <TileView @tile={{split.first}} @container={{@container}} />\n      </Panel>\n      <Handle class=\"nvp__window-container__handle\" aria-label={{@container.resizeLabel}} />\n      <Panel class=\"nvp__window-container__panel\" @minSize={{MIN_SIZE}}>\n        <TileView @tile={{split.second}} @container={{@container}} />\n      </Panel>\n    </Resizable>\n  {{else}}\n    <div class=\"nvp__window-container__tile\" {{hostSlot (@container.slotFor (itemOf @tile)) @container}}></div>\n  {{/if}}\n{{/let}}", {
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
    active: undefined
  };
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
    shown.arranged = arranged;
    shown.tree = tree;
    return tree;
  }
  /**
  * The tile that last had the focus splits along its longer side.
  */
  static {
    n(this.prototype, "tree", [cached]);
  }
  #split(tree, item) {
    const items = itemsOf(tree);
    const target = items.includes(this.#shown.active) ? this.#shown.active : items.at(-1);
    const slot = this.#slots.get(target);
    const box = this.#element?.getBoundingClientRect() ?? DEFAULT_SHAPE;
    const measured = slot?.isConnected ? slot.getBoundingClientRect() : undefined;
    const shape = measured && measured.width > 0 ? measured : shapeOf(tree, target, box.width || DEFAULT_SHAPE.width, box.height || DEFAULT_SHAPE.height) ?? DEFAULT_SHAPE;
    const zone = shape.width >= shape.height ? "right" : "bottom";
    return splitAt(tree, target, item, zone);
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
  }
  cancel() {
    if (this.#drop) this.#drop.hidden = true;
  }
  static {
    setComponentTemplate(precompileTemplate("<div class=\"nvp__window-container\" {{this.attach}} ...attributes>\n  {{#if this.tree}}\n    <TileView @tile={{this.tree}} @container={{this}} />\n  {{/if}}\n\n  <div class=\"nvp__window-container__drop\" hidden {{this.attachDrop}}></div>\n</div>\n\n{{#each @windows as |item|}}\n  {{#in-element (this.slotFor item) insertBefore=null}}\n    {{yield item}}\n  {{/in-element}}\n{{/each}}", {
      strictMode: true,
      scope: () => ({
        TileView
      })
    }), this);
  }
}

export { WindowContainer };
//# sourceMappingURL=window-container.js.map
