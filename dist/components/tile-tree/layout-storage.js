import { assert } from '@ember/debug';
import { buildWaiter } from '@ember/test-waiters';
import { restore, save } from './tree.js';

/**
 * Tests wait for the layout to go out.
 */
const saving = buildWaiter("nvp.ui:tile-tree-layout");

/**
 * The layout that `storageKey` keeps, as JSON, or `null`.
 */
function readLayout(storageKey) {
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
function writeLayout(storageKey, layout) {
  try {
    if (layout === null) localStorage.removeItem(storageKey);else localStorage.setItem(storageKey, JSON.stringify(layout));
  } catch {
    /**
     * Storage can be blocked or full. The tiles still work.
     */
  }
}

/**
 * The tree of the saved layout, or else of `defaultLayout`, with the items of `tiles`.
 */
function restoreLayout(storageKey, defaultLayout, tiles, setSizes) {
  const itemFor = index => tiles[index];
  const missing = [];
  const saved = restore(readLayout(storageKey), index => {
    const item = itemFor(index);
    if (item === undefined) missing.push(index);
    return item;
  }, setSizes);
  assert(`The layout that <TileTree> saved under the @storageKey "${storageKey}" has windows that are not in @tiles, at index ${missing.join(", ")}. @tiles has ${tiles.length}. Keep the list of windows after a reload, and render <TileTree> once the list is there. To drop the saved layout, remove "${storageKey}" from localStorage.`, missing.length === 0);
  return saved ?? restore(defaultLayout, itemFor, setSizes);
}

/**
 * The layout of `tree`, with each window as its index in `tiles`,
 * and the ids of the splits in it.
 */
function layoutOf(tree, tiles, sizesOf) {
  const indexes = new Map();
  const splits = new Set();
  tiles.forEach((item, index) => indexes.set(item, index));
  const layout = tree ? save(tree, item => indexes.get(item) ?? -1, split => {
    splits.add(split.id);
    return sizesOf(split);
  }) : null;
  return {
    layout,
    splits
  };
}

/**
 * Many changes in one task, such as each panel of a new split,
 * run `save` once, after the render.
 */
function batchSaves(save) {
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

export { batchSaves, layoutOf, restoreLayout, writeLayout };
//# sourceMappingURL=layout-storage.js.map
