import "../variables.css";
import "./styles.css";

import Component from "@glimmer/component";
import { cached, tracked } from "@glimmer/tracking";
import { assert } from "@ember/debug";
import { isDestroying } from "@ember/destroyable";
import { renderSettled } from "@ember/renderer";
import { buildWaiter } from "@ember/test-waiters";

import { modifier } from "ember-modifier";
import { Handle, Panel, Resizable } from "ember-primitives/components/resizable";

import { reducedMotion, scaleOf } from "../-private/animations.ts";
import { createSlot, minSizeAskedBy, sizeAskedBy, tileOf } from "../-private/window-tiles.ts";
import {
  isSplit,
  itemsOf,
  move,
  parentOf,
  restore,
  rotate,
  save,
  shapeOf,
  splitAt,
  toEdge,
  without,
} from "./tree.ts";

import type { TileHost } from "../-private/window-tiles.ts";
import type { Direction, Split, Tile, WindowLayout, WindowTile, Zone } from "./tree.ts";
import type { TOC } from "@ember/component/template-only";

export interface TileTreeSignature<T> {
  /**
   * The box that the tiles fill. Give it a height.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * One tile for each item, in a tree of splits.
     * A new item splits the tile that last had the focus.
     * When an item goes away, the other half of its split takes the space.
     */
    tiles: readonly T[];

    /**
     * Accessible name of the handles between the tiles.
     * Default: `"Resize windows"`.
     */
    resizeLabel?: string;

    /**
     * The `localStorage` key that keeps the tiles and their sizes
     * after a reload. Without it, the layout is not saved.
     *
     * The layout knows a window by its index in `@tiles`,
     * so keep the list, in its order, after a reload too.
     * Render the container once the list is there: in development,
     * a saved window that is not in `@tiles` throws an error.
     */
    storageKey?: string;

    /**
     * The tiles and their sizes when there is no saved layout,
     * for example on the first visit.
     * It has the shape that `@storageKey` saves:
     * a window is its index in `@tiles`,
     * and a split has its orientation and the sizes of its two halves in percent.
     *
     * A window that the layout does not place splits a tile, as a new window does.
     */
    defaultLayout?: WindowLayout;
  };
  Blocks: {
    /**
     * Renders once for each item.
     * Put a `<Window>` in it: the window fills its tile, and does not float.
     *
     * `tile` moves the window, moves the focus from it, or turns its split,
     * for example from keyboard shortcuts.
     */
    default: [item: T, tile: WindowTile];
  };
}

/**
 * Tests wait for the layout to go out.
 */
const saving = buildWaiter("nvp.ui:tile-tree-layout");

/**
 * In percent of the split, so that a drag on a handle cannot hide a tile.
 */
const MIN_SIZE = 10;

/**
 * Tests wait for the windows to reach their new tiles.
 */
const moving = buildWaiter("nvp.ui:tile-tree-move");

/**
 * The side of the next tile that a window takes, so that it passes that tile.
 */
const ZONES: Record<Direction, Zone> = { left: "left", right: "right", up: "top", down: "bottom" };

const MOVE = { duration: 200, easing: "cubic-bezier(0.2, 0, 0, 1)" };

const FOCUSABLE = [
  "a[href]",
  "button:not([disabled])",
  "input:not([disabled])",
  "select:not([disabled])",
  "textarea:not([disabled])",
  "[tabindex]:not([tabindex='-1'])",
].join(", ");

/**
 * The body of the window in a slot, and not of a window inside it.
 */
const bodyOf = (slot: HTMLElement) =>
  slot.querySelector<HTMLElement>(":scope > .nvp__window > .nvp__window__body");

/**
 * The aspect of a container that is not on the page yet.
 */
const DEFAULT_SHAPE = { width: 16, height: 9 };

/**
 * Glint does not narrow a union with a type guard in a template.
 */
const splitOf = (tile: Tile<unknown>): Split<unknown> | undefined =>
  isSplit(tile) ? tile : undefined;

const itemOf = (tile: Tile<unknown>): unknown => (isSplit(tile) ? undefined : tile.item);

/**
 * What the tiles need from their container.
 * The container has a type parameter, and the tiles do not need it.
 */
interface Tiles {
  resizeLabel: string;
  sizeOf(split: Split<unknown>, half: 0 | 1): number | undefined;
  minSizeOf(split: Split<unknown>, half: 0 | 1): number | `${number}px`;
  sizesChanged(split: Split<unknown>, sizes: number[]): void;
  slotFor(item: unknown): HTMLElement;
  restoreFocus(slot: HTMLElement): void;
  isMaximized(item: unknown): boolean;
}

/**
 * The slot of a window stays the same when its tile moves.
 * Only the tile around it changes.
 */
const hostSlot = modifier<{
  Element: HTMLElement;
  Args: { Positional: [slot: HTMLElement, container: Tiles] };
}>((host, [slot, container]) => {
  host.append(slot);
  container.restoreFocus(slot);

  return () => {
    if (slot.parentElement === host) slot.remove();
  };
});

const TileView: TOC<{
  Args: { tile: Tile<unknown>; container: Tiles };
}> = <template>
  {{#let (splitOf @tile) as |split|}}
    {{#if split}}
      {{! A new id is a new split. It gets new panels, with its own sizes. }}
      {{#each (array split) key="id" as |current|}}
        <Resizable
          class="nvp__tile-tree__split"
          @orientation={{current.orientation}}
          @onLayoutChange={{fn @container.sizesChanged current}}
        >
          <Panel
            class="nvp__tile-tree__panel"
            @minSize={{@container.minSizeOf current 0}}
            @size={{@container.sizeOf current 0}}
          >
            <TileView @tile={{current.first}} @container={{@container}} />
          </Panel>
          <Handle class="nvp__tile-tree__handle" aria-label={{@container.resizeLabel}} />
          <Panel
            class="nvp__tile-tree__panel"
            @minSize={{@container.minSizeOf current 1}}
            @size={{@container.sizeOf current 1}}
          >
            <TileView @tile={{current.second}} @container={{@container}} />
          </Panel>
        </Resizable>
      {{/each}}
    {{else}}
      <div
        class="nvp__tile-tree__tile"
        data-maximized={{if (@container.isMaximized (itemOf @tile)) ""}}
        {{hostSlot (@container.slotFor (itemOf @tile)) @container}}
      ></div>
    {{/if}}
  {{/let}}
</template>;

/**
 * Tiles the windows in it, as a tiling window manager does.
 *
 * Each window fills a tile of a tree of splits.
 * A drag on a handle between two tiles resizes them.
 * A drag on the title bar of a window, onto another tile,
 * moves the window to the side of that tile that is nearest to the pointer.
 *
 * A maximized window covers the container, and the tiles under it keep their places.
 * While it covers them, the windows do not move.
 */
export class TileTree<T> extends Component<TileTreeSignature<T>> implements TileHost {
  /**
   * The tree after the last move of a tile.
   * New and removed windows change the tree from there.
   */
  @tracked arranged: Tile<unknown> | null | undefined;

  /**
   * The maximized window, and the windows that it covers.
   * `ended` stays once a new window or the close of the maximized one ends it,
   * so that the maximize does not come back when the tiles change again.
   */
  @tracked covering: { item: unknown; covered: Set<unknown>; ended: boolean } | undefined;

  /**
   * Not tracked: the tree changes from what the last render showed,
   * and the window that last had the focus does not change the page.
   */
  #shown: {
    arranged: Tile<unknown> | null | undefined;
    tree: Tile<unknown> | null;
    active: unknown;
    restored: boolean;
  } = { arranged: undefined, tree: null, active: undefined, restored: false };

  /**
   * The sizes of the halves of each split, by its id, in percent.
   * The panels keep the sizes on the page. These are for `@storageKey`,
   * and for a split that renders again, such as after a move.
   */
  #sizes = new Map<number, [number, number]>();

  #slots = new Map<unknown, HTMLElement>();
  #focused = new WeakMap<HTMLElement, HTMLElement>();
  #element: HTMLElement | undefined;
  #drop: HTMLElement | undefined;

  /**
   * A new window ends the maximize, so that it shows.
   * A closed window that was maximized ends it too.
   */
  get maximized(): { item: unknown } | undefined {
    const covering = this.covering;

    if (!covering || covering.ended) return;

    let shown = false;

    for (const item of this.args.tiles) {
      if (!covering.covered.has(item)) return;
      if (item === covering.item) shown = true;
    }

    return shown ? covering : undefined;
  }

  isMaximized = (item: unknown) => this.maximized?.item === item;

  /**
   * The window grows from its tile to the container, and shrinks back, as in a move.
   * A click is not in a render, so the move waits for the render.
   */
  toggleMaximized = (item: unknown) => {
    const before = this.#measure();
    const token = moving.beginAsync();

    this.#shown.active = item;
    this.covering = this.isMaximized(item)
      ? undefined
      : { item, covered: new Set(this.args.tiles), ended: false };

    void renderSettled()
      .then(() => this.#move(before))
      .finally(() => moving.endAsync(token));
  };

  get resizeLabel() {
    return this.args.resizeLabel ?? "Resize windows";
  }

  /**
   * The tree has a tile for each window, and only those.
   * It changes from the tree of the last render, so a new window
   * does not move the tiles that are already on the page.
   */
  @cached
  get tree(): Tile<unknown> | null {
    const shown = this.#shown;
    const arranged = this.arranged;
    let tree = arranged === shown.arranged ? shown.tree : (arranged ?? null);
    const tiles = new Set<unknown>(this.args.tiles);
    const covering = this.covering;

    if (!shown.restored) {
      shown.restored = true;
      tree = this.#restore();
    }

    for (const item of itemsOf(tree)) {
      if (tiles.has(item)) continue;

      tree = without(tree, item);
      this.#slots.delete(item);

      if (covering && covering.item === item) covering.ended = true;
    }

    const placed = new Set(itemsOf(tree));
    const focused = shown.active;

    for (const item of tiles) {
      if (placed.has(item)) continue;

      tree = tree ? this.#split(tree, item) : { item };

      if (covering && !covering.covered.has(item)) covering.ended = true;

      /**
       * The next new tile in this change splits this one.
       */
      shown.active = item;
    }

    /**
     * A new tile does not take the focus, so the tile that had it stays active,
     * and gets the focus back after its slot moves.
     */
    if (focused !== undefined && tiles.has(focused)) shown.active = focused;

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

  #restore() {
    const { tiles, defaultLayout, storageKey } = this.args;
    const itemFor = (index: number) => tiles[index];
    const setSizes = (split: Split<unknown>, sizes: [number, number]) =>
      this.#sizes.set(split.id, sizes);
    const missing: number[] = [];
    const saved = restore(
      this.#stored(),
      (index) => {
        const item = itemFor(index);

        if (item === undefined) missing.push(index);

        return item;
      },
      setSizes,
    );

    assert(
      `The layout that <TileTree> saved under the @storageKey "${storageKey}" has windows that are not in @tiles, at index ${missing.join(", ")}. @tiles has ${tiles.length}. Keep the list of windows after a reload, and render <TileTree> once the list is there. To drop the saved layout, remove "${storageKey}" from localStorage.`,
      missing.length === 0,
    );

    return saved ?? restore(defaultLayout, itemFor, setSizes);
  }

  #stored(): unknown {
    const { storageKey } = this.args;

    if (!storageKey) return null;

    try {
      return JSON.parse(localStorage.getItem(storageKey) ?? "null");
    } catch {
      /**
       * Storage can be blocked, as in a private window, or hold other text.
       */
      return null;
    }
  }

  /**
   * Where each window was before the tree changed, as on the screen.
   */
  #before: Map<HTMLElement, DOMRect> | undefined;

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

    const before = this.#measure();

    this.#before = before;

    const token = moving.beginAsync();

    queueMicrotask(() => {
      this.#before = undefined;

      void this.#move(before).finally(() => moving.endAsync(token));
    });
  }

  #measure() {
    const before = new Map<HTMLElement, DOMRect>();

    for (const slot of this.#slots.values()) {
      if (!slot.isConnected) continue;

      before.set(slot, slot.getBoundingClientRect());
    }

    return before;
  }

  async #move(before: Map<HTMLElement, DOMRect>) {
    const element = this.#element;

    if (!element || isDestroying(this)) return;
    if (reducedMotion()) return;

    const scale = scaleOf(element);
    const animations: Animation[] = [];
    const run = ++this.#lastMove;
    const active = this.#slots.get(this.#shown.active);

    for (const slot of this.#slots.values()) {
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
            MOVE,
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
        MOVE,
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

  #saveQueued = false;

  /**
   * Many changes in one task, such as each panel of a new split,
   * send the layout out once, after the render.
   * Without `@storageKey`, this still drops the sizes of splits that are gone.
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
    const { storageKey, tiles } = this.args;

    if (isDestroying(this)) return;

    const indexes = new Map<unknown, number>();

    tiles.forEach((item, index) => indexes.set(item, index));

    const tree = this.#shown.tree;
    const live = new Set<number>();
    const layout = tree
      ? save(
          tree,
          (item) => indexes.get(item) ?? -1,
          (split) => {
            live.add(split.id);

            return this.#sizes.get(split.id) ?? [50, 50];
          },
        )
      : null;

    for (const id of this.#sizes.keys()) {
      if (!live.has(id)) this.#sizes.delete(id);
    }

    if (!storageKey) return;

    try {
      if (layout === null) localStorage.removeItem(storageKey);
      else localStorage.setItem(storageKey, JSON.stringify(layout));
    } catch {
      /**
       * Storage can be blocked or full. The tiles still work.
       */
    }
  }

  sizeOf = (split: Split<unknown>, half: 0 | 1) => this.#sizes.get(split.id)?.[half];

  /**
   * A half without a `@minWidth` or `@minHeight` along the split keeps `MIN_SIZE`,
   * so that a drag cannot hide it.
   */
  minSizeOf = (split: Split<unknown>, half: 0 | 1): number | `${number}px` => {
    const px = this.#minPxOf(half === 0 ? split.first : split.second, split.orientation);

    return px > 0 ? `${px}px` : MIN_SIZE;
  };

  /**
   * In pixels. Tiles side by side along the axis add up their minimums.
   * Across the axis, the largest minimum wins.
   */
  #minPxOf(tile: Tile<unknown>, axis: Split<unknown>["orientation"]): number {
    if (!isSplit(tile)) {
      const slot = this.#slots.get(tile.item);

      return (slot && minSizeAskedBy(slot, axis)) ?? 0;
    }

    const first = this.#minPxOf(tile.first, axis);
    const second = this.#minPxOf(tile.second, axis);

    return tile.orientation === axis ? first + second : Math.max(first, second);
  }

  sizesChanged = (split: Split<unknown>, sizes: number[]) => {
    const [first, second] = sizes;

    if (first === undefined || second === undefined) return;

    this.#sizes.set(split.id, [first, second]);
    this.#queueSave();
  };

  /**
   * The tile that last had the focus splits along its longer side.
   */
  #split(tree: Tile<unknown>, item: unknown) {
    const items = itemsOf(tree);
    const target = items.includes(this.#shown.active) ? this.#shown.active : items.at(-1);
    const slot = this.#slots.get(target);
    const box = this.#element?.getBoundingClientRect() ?? DEFAULT_SHAPE;
    const measured = slot?.isConnected ? slot.getBoundingClientRect() : undefined;
    const shape =
      measured && measured.width > 0
        ? measured
        : (shapeOf(
            tree,
            target,
            box.width || DEFAULT_SHAPE.width,
            box.height || DEFAULT_SHAPE.height,
          ) ?? DEFAULT_SHAPE);
    const zone: Zone = shape.width >= shape.height ? "right" : "bottom";
    const split = splitAt(tree, target, item, zone);

    this.#askSize(split, item);

    return split;
  }

  /**
   * A window that gets a new split, as a new or a moved window,
   * gets the `@size` that it asks for, and the other half gets the rest.
   * Each half keeps `MIN_SIZE`.
   */
  #askSize(tree: Tile<unknown> | null, item: unknown) {
    const slot = this.#slots.get(item);
    const asked = slot ? sizeAskedBy(slot) : undefined;
    const split = parentOf(tree, item);

    if (asked === undefined || !split) return;

    const size = Math.min(Math.max(asked, MIN_SIZE), 100 - MIN_SIZE);
    const first = !isSplit(split.first) && split.first.item === item;

    this.#sizes.set(split.id, first ? [size, 100 - size] : [100 - size, size]);
  }

  slotFor = (item: unknown) => {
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
   * Other slots move too, and only the active window had the focus.
   */
  restoreFocus(slot: HTMLElement) {
    const focused = this.#focused.get(slot);
    const active = document.activeElement;

    if (this.#slots.get(this.#shown.active) !== slot) return;
    if (!focused || !slot.contains(focused)) return;
    if (active && active !== document.body) return;

    focused.focus({ preventScroll: true });
  }

  #itemOf(target: EventTarget | null) {
    if (!(target instanceof Element)) return;

    const tile = tileOf(target);

    return tile?.host === this ? tile : undefined;
  }

  attach = modifier((element: HTMLElement) => {
    this.#element = element;

    const focusIn = (event: FocusEvent) => {
      const found = this.#itemOf(event.target);

      if (!found || !(event.target instanceof HTMLElement)) return;

      this.#shown.active = found.item;
      this.#focused.set(found.slot, event.target);
    };

    const press = (event: PointerEvent) => {
      const found = this.#itemOf(event.target);

      if (found) this.#shown.active = found.item;
    };

    element.addEventListener("focusin", focusIn);
    element.addEventListener("pointerdown", press, { capture: true });

    return () => {
      element.removeEventListener("focusin", focusIn);
      element.removeEventListener("pointerdown", press, { capture: true });
      this.#element = undefined;
    };
  });

  /**
   * The container can not get smaller than the `@minWidth` and `@minHeight` of its tiles,
   * with its padding.
   * The tree changes when a tile opens, closes, or moves.
   */
  get minimum() {
    const tree = this.tree;

    return {
      width: tree ? this.#minPxOf(tree, "horizontal") : 0,
      height: tree ? this.#minPxOf(tree, "vertical") : 0,
    };
  }

  keepMinimum = modifier((element: HTMLElement, [minimum]: [{ width: number; height: number }]) => {
    const length = (px: number) => (px > 0 ? `calc(${px}px + 2 * var(--tile-tree-gap))` : "");

    element.style.minWidth = length(minimum.width);
    element.style.minHeight = length(minimum.height);
  });

  attachDrop = modifier((element: HTMLElement) => {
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
  #targetAt(moving: unknown, x: number, y: number) {
    for (const [item, slot] of this.#slots) {
      if (item === moving || !slot.isConnected) continue;

      const rect = slot.getBoundingClientRect();

      if (x < rect.left || x > rect.right || y < rect.top || y > rect.bottom) continue;

      const reach: [Zone, number][] = [
        ["left", (x - rect.left) / rect.width],
        ["right", (rect.right - x) / rect.width],
        ["top", (y - rect.top) / rect.height],
        ["bottom", (rect.bottom - y) / rect.height],
      ];
      const [zone] = reach.reduce((nearest, each) => (each[1] < nearest[1] ? each : nearest));

      return { item, zone, rect };
    }
  }

  preview(item: unknown, x: number, y: number) {
    const drop = this.#drop;
    const element = this.#element;
    const target = this.#targetAt(item, x, y);

    if (!drop || !element) return;

    if (!target || this.maximized) {
      drop.hidden = true;

      return;
    }

    /**
     * The box of the container can be scaled, as in a test.
     * The styles of the preview are in its own pixels.
     */
    const box = element.getBoundingClientRect();
    const scale = box.width / element.offsetWidth || 1;
    const { rect, zone } = target;
    const half = {
      left: zone === "right" ? rect.left + rect.width / 2 : rect.left,
      top: zone === "bottom" ? rect.top + rect.height / 2 : rect.top,
      width: zone === "left" || zone === "right" ? rect.width / 2 : rect.width,
      height: zone === "top" || zone === "bottom" ? rect.height / 2 : rect.height,
    };

    drop.style.left = `${(half.left - box.left) / scale - element.clientLeft}px`;
    drop.style.top = `${(half.top - box.top) / scale - element.clientTop}px`;
    drop.style.width = `${half.width / scale}px`;
    drop.style.height = `${half.height / scale}px`;
    drop.dataset["zone"] = zone;
    drop.hidden = false;
  }

  drop(item: unknown, x: number, y: number) {
    const target = this.#targetAt(item, x, y);

    this.cancel();

    if (!target || this.maximized) return;

    this.#shown.active = item;
    this.arranged = move(this.#shown.tree, item, target.item, target.zone);
    this.#askSize(this.arranged, item);
  }

  cancel() {
    if (this.#drop) this.#drop.hidden = true;
  }

  tileFor = (item: unknown): WindowTile => ({
    move: (direction) => this.#moveToward(item, direction),
    focus: (direction) => this.#focusToward(item, direction),
    rotate: () => this.#rotate(item),
  });

  /**
   * A new window puts the focus on its close button or its body, which are no place to type.
   * So the focus goes back only to a field in the body, and else to the first one.
   * A window with no field gets the focus on its body, to scroll it.
   */
  #focusToward(item: unknown, direction: Direction) {
    const slot = this.#slots.get(item);

    if (!slot?.isConnected || this.maximized) return;

    const target = this.#nextTo(item, slot.getBoundingClientRect(), direction);
    const next = target === undefined ? undefined : this.#slots.get(target);

    if (!next) return;

    const kept = this.#focused.get(next);
    const body = bodyOf(next);
    const element =
      kept && kept !== body && body?.contains(kept)
        ? kept
        : (body?.querySelector<HTMLElement>(FOCUSABLE) ?? body);

    element?.focus();

    /**
     * Some browsers focus a body that scrolls, and others do not.
     */
    if (!element || document.activeElement !== element) {
      next.querySelector<HTMLElement>(FOCUSABLE)?.focus();
    }
  }

  #rotate(item: unknown) {
    if (this.maximized) return;

    const tree = this.#shown.tree;
    const turned = rotate(tree, item, (from, to) => {
      const sizes = this.#sizes.get(from.id);

      if (sizes) this.#sizes.set(to.id, to.first === from.first ? sizes : [sizes[1], sizes[0]]);
    });

    if (turned === tree) return;

    this.#shown.active = item;
    this.arranged = turned;
  }

  #moveToward(item: unknown, direction: Direction) {
    const slot = this.#slots.get(item);

    if (!slot?.isConnected || this.maximized) return;

    const target = this.#nextTo(item, slot.getBoundingClientRect(), direction);
    const zone = ZONES[direction];
    const tree = this.#shown.tree;
    const moved = target === undefined ? toEdge(tree, item, zone) : move(tree, item, target, zone);

    if (moved === tree) return;

    this.#shown.active = item;
    this.arranged = moved;
    this.#askSize(moved, item);
  }

  /**
   * The nearest tile in the direction, of those that share some of
   * the height (left, right) or the width (up, down) of `from`.
   * Of two at the same distance, the one that shares more wins.
   */
  #nextTo(item: unknown, from: DOMRect, direction: Direction) {
    let found: { item: unknown; distance: number; shared: number } | undefined;

    for (const [other, slot] of this.#slots) {
      if (other === item || !slot.isConnected) continue;

      const rect = slot.getBoundingClientRect();
      const across = direction === "left" || direction === "right";
      const shared = across
        ? Math.min(rect.bottom, from.bottom) - Math.max(rect.top, from.top)
        : Math.min(rect.right, from.right) - Math.max(rect.left, from.left);
      const distance = {
        left: from.left - rect.right,
        right: rect.left - from.right,
        up: from.top - rect.bottom,
        down: rect.top - from.bottom,
      }[direction];

      /**
       * The gap between two tiles is the only space between them,
       * and a tile on the other side of `from` is a negative distance.
       */
      if (shared <= 1 || distance < -1) continue;

      const nearer =
        !found ||
        distance < found.distance - 1 ||
        (Math.abs(distance - found.distance) <= 1 && shared > found.shared);

      if (nearer) found = { item: other, distance, shared };
    }

    return found?.item;
  }

  <template>
    {{! The windows render first, so the tree knows the @size that each one asks for. }}
    {{#each @tiles as |item|}}
      {{#in-element (this.slotFor item) insertBefore=null}}
        {{yield item (this.tileFor item)}}
      {{/in-element}}
    {{/each}}

    <div
      class="nvp__tile-tree"
      data-maximized={{if this.maximized ""}}
      {{this.attach}}
      {{this.keepMinimum this.minimum}}
      ...attributes
    >
      {{#if this.tree}}
        <TileView @tile={{this.tree}} @container={{this}} />
      {{/if}}

      <div class="nvp__tile-tree__drop" hidden {{this.attachDrop}}></div>
    </div>
  </template>
}
