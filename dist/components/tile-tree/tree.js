import { assert } from '@ember/debug';

/**
 * `horizontal` puts the two halves side by side, `vertical` stacks them.
 */

/**
 * The side of a tile that a new or moved tile takes.
 */

/**
 * Where a window moves from its tile, as on the screen.
 */

/**
 * What the block of a `TileTree` can do with the tile of its window,
 * for example from keyboard shortcuts.
 */

/**
 * Each split has two halves, as in a dwindle layout.
 * A tile that leaves gives its space to the other half.
 */

let lastId = 0;
const nextId = () => ++lastId;
function isSplit(tile) {
  return "orientation" in tile;
}
function itemsOf(tile, into = []) {
  if (!tile) return into;
  if (isSplit(tile)) {
    itemsOf(tile.first, into);
    itemsOf(tile.second, into);
  } else {
    into.push(tile.item);
  }
  return into;
}

/**
 * The tree stays immutable, so the template re-renders only the changed path.
 */
function without(tile, item) {
  if (!tile) return null;
  if (!isSplit(tile)) return tile.item === item ? null : tile;
  const first = without(tile.first, item);
  const second = without(tile.second, item);
  if (!first) return second;
  if (!second) return first;
  if (first === tile.first && second === tile.second) return tile;
  return {
    ...tile,
    first,
    second
  };
}

/**
 * Splits the tile of `target` in two, and puts `item` on the `zone` side.
 */
function splitAt(tile, target, item, zone) {
  if (!isSplit(tile)) {
    if (tile.item !== target) return tile;
    const orientation = zone === "left" || zone === "right" ? "horizontal" : "vertical";
    const added = {
      item
    };
    const id = nextId();
    return zone === "left" || zone === "top" ? {
      id,
      orientation,
      first: added,
      second: tile
    } : {
      id,
      orientation,
      first: tile,
      second: added
    };
  }
  const first = splitAt(tile.first, target, item, zone);
  const second = splitAt(tile.second, target, item, zone);
  if (first === tile.first && second === tile.second) return tile;
  return {
    ...tile,
    first,
    second
  };
}

/**
 * The split that has the tile of `item` as one of its two halves.
 */
function parentOf(tile, item) {
  if (!tile || !isSplit(tile)) return;
  for (const half of [tile.first, tile.second]) {
    if (!isSplit(half) && half.item === item) return tile;
  }
  return parentOf(tile.first, item) ?? parentOf(tile.second, item);
}

/**
 * Moves the tile of `item` to the `zone` side of the tile of `target`.
 */
function move(tile, item, target, zone) {
  if (item === target) return tile;
  const rest = without(tile, item);
  return rest ? splitAt(rest, target, item, zone) : {
    item
  };
}

/**
 * The tile of `item` touches the `zone` side of the tree,
 * along all of it.
 */
function spans(tile, item, zone) {
  if (!isSplit(tile)) return tile.item === item;
  const orientation = zone === "left" || zone === "right" ? "horizontal" : "vertical";
  if (tile.orientation !== orientation) return false;
  return spans(zone === "left" || zone === "top" ? tile.first : tile.second, item, zone);
}

/**
 * Moves the tile of `item` to the `zone` side of the whole tree,
 * where it takes the full width or height.
 * A tile that is already there stays, with the sizes of its splits.
 */
function toEdge(tile, item, zone) {
  if (!tile || spans(tile, item, zone)) return tile;
  const orientation = zone === "left" || zone === "right" ? "horizontal" : "vertical";
  const rest = without(tile, item);
  if (!rest) return tile;
  const moved = {
    item
  };
  const id = nextId();
  return zone === "left" || zone === "top" ? {
    id,
    orientation,
    first: moved,
    second: rest
  } : {
    id,
    orientation,
    first: rest,
    second: moved
  };
}

/**
 * Turns the split that holds the tile of `item` a quarter turn clockwise.
 * The turned split is a new split, so `turned` can carry its sizes over.
 */
function rotate(tile, item, turned) {
  const split = parentOf(tile, item);
  if (!tile || !split) return tile;
  const to = split.orientation === "horizontal" ? {
    id: nextId(),
    orientation: "vertical",
    first: split.first,
    second: split.second
  } : {
    id: nextId(),
    orientation: "horizontal",
    first: split.second,
    second: split.first
  };
  turned(split, to);
  return replace(tile, split, to);
}
function replace(tile, from, to) {
  if (tile === from) return to;
  if (!isSplit(tile)) return tile;
  const first = replace(tile.first, from, to);
  const second = replace(tile.second, from, to);
  if (first === tile.first && second === tile.second) return tile;
  return {
    ...tile,
    first,
    second
  };
}

/**
 * The size of the tile of `item`, in a box of `width` by `height`,
 * when each split shares its space equally.
 * The handles between the halves do not count.
 */
function shapeOf(tile, item, width, height) {
  if (!isSplit(tile)) return tile.item === item ? {
    width,
    height
  } : undefined;
  const half = tile.orientation === "horizontal" ? {
    width: width / 2,
    height
  } : {
    width,
    height: height / 2
  };
  return shapeOf(tile.first, item, half.width, half.height) ?? shapeOf(tile.second, item, half.width, half.height);
}

/**
 * The tiles and their sizes, as JSON.
 * A window is the index of its item in `@tiles`.
 * A split has its orientation, and the sizes of its two halves in percent.
 */

function save(tile, keyOf, sizesOf) {
  if (!isSplit(tile)) return keyOf(tile.item);
  return {
    orientation: tile.orientation,
    sizes: sizesOf(tile),
    first: save(tile.first, keyOf, sizesOf),
    second: save(tile.second, keyOf, sizesOf)
  };
}
function isSize(value) {
  return typeof value === "number" && Number.isFinite(value) && value >= 0;
}
function indexesOf(saved, into = []) {
  if (typeof saved === "number") {
    into.push(saved);
  } else if (typeof saved === "object" && saved !== null) {
    const {
      first,
      second
    } = saved;
    indexesOf(first, into);
    indexesOf(second, into);
  }
  return into;
}
function repeatedIn(saved) {
  const indexes = indexesOf(saved);
  return Array.from(new Set(indexes.filter((index, at) => indexes.indexOf(index) !== at)));
}

/**
 * A saved layout can come from storage that an older version wrote,
 * so anything that is not a layout is no tile.
 * An index with no item is no tile, and the other half of its split takes its place.
 * A window has one tile, so in development, an index that comes twice is an error.
 */
function restore(saved, itemFor, setSizes) {
  assert(`A layout of <TileTree> has the same window in more than one tile, at index ${repeatedIn(saved).join(", ")}. Each index of @tiles can be in a layout once.`, repeatedIn(saved).length === 0);
  return tileFrom(saved, itemFor, setSizes);
}
function tileFrom(saved, itemFor, setSizes) {
  if (typeof saved === "number") {
    const item = itemFor(saved);
    return item === undefined ? null : {
      item
    };
  }
  if (typeof saved !== "object" || saved === null) return null;
  const {
    orientation,
    sizes,
    first,
    second
  } = saved;
  if (orientation !== "horizontal" && orientation !== "vertical") return null;
  const restoredFirst = tileFrom(first, itemFor, setSizes);
  const restoredSecond = tileFrom(second, itemFor, setSizes);
  if (!restoredFirst) return restoredSecond;
  if (!restoredSecond) return restoredFirst;
  const split = {
    id: nextId(),
    orientation,
    first: restoredFirst,
    second: restoredSecond
  };
  if (Array.isArray(sizes) && sizes.length === 2 && isSize(sizes[0]) && isSize(sizes[1])) {
    setSizes(split, [sizes[0], sizes[1]]);
  }
  return split;
}

export { isSplit, itemsOf, move, parentOf, restore, rotate, save, shapeOf, splitAt, toEdge, without };
//# sourceMappingURL=tree.js.map
