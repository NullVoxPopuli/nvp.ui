import { assert } from "@ember/debug";
import { buildWaiter } from "@ember/test-waiters";

import { restore, save } from "./tree.ts";

import type { Split, Tile, WindowLayout } from "./tree.ts";

/**
 * Tests wait for the layout to go out.
 */
const saving = buildWaiter("nvp.ui:tile-tree-layout");

/**
 * The layout that `storageKey` keeps, as JSON, or `null`.
 */
function readLayout(storageKey: string | undefined): unknown {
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

export function writeLayout(storageKey: string, layout: WindowLayout | null) {
  try {
    if (layout === null) localStorage.removeItem(storageKey);
    else localStorage.setItem(storageKey, JSON.stringify(layout));
  } catch {
    /**
     * Storage can be blocked or full. The tiles still work.
     */
  }
}

/**
 * The tree of the saved layout, or else of `defaultLayout`, with the items of `tiles`.
 */
export function restoreLayout<T>(
  storageKey: string | undefined,
  defaultLayout: WindowLayout | undefined,
  tiles: readonly T[],
  setSizes: (split: Split<T>, sizes: [number, number]) => void,
): Tile<T> | null {
  const itemFor = (index: number) => tiles[index];
  const missing: number[] = [];
  const saved = restore(
    readLayout(storageKey),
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

/**
 * The layout of `tree`, with each window as its index in `tiles`,
 * and the ids of the splits in it.
 */
export function layoutOf<T>(
  tree: Tile<T> | null,
  tiles: readonly T[],
  sizesOf: (split: Split<T>) => [number, number],
): { layout: WindowLayout | null; splits: Set<number> } {
  const indexes = new Map<T, number>();
  const splits = new Set<number>();

  tiles.forEach((item, index) => indexes.set(item, index));

  const layout = tree
    ? save(
        tree,
        (item) => indexes.get(item) ?? -1,
        (split) => {
          splits.add(split.id);

          return sizesOf(split);
        },
      )
    : null;

  return { layout, splits };
}

/**
 * Many changes in one task, such as each panel of a new split,
 * run `save` once, after the render.
 */
export function batchSaves(save: () => void): () => void {
  let queued = false;

  return () => {
    if (queued) return;

    queued = true;

    const token = saving.beginAsync();

    queueMicrotask(() => {
      queued = false;

      try {
        save();
      } finally {
        saving.endAsync(token);
      }
    });
  };
}
