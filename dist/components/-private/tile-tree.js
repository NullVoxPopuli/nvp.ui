/**
 * `horizontal` puts the two halves side by side, `vertical` stacks them.
 */

/**
 * The side of a tile that a new or moved tile takes.
 */

/**
 * Each split has two halves, as in a dwindle layout.
 * A tile that leaves gives its space to the other half.
 */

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
    orientation: tile.orientation,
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
    return zone === "left" || zone === "top" ? {
      orientation,
      first: added,
      second: tile
    } : {
      orientation,
      first: tile,
      second: added
    };
  }
  const first = splitAt(tile.first, target, item, zone);
  const second = splitAt(tile.second, target, item, zone);
  if (first === tile.first && second === tile.second) return tile;
  return {
    orientation: tile.orientation,
    first,
    second
  };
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

export { isSplit, itemsOf, move, shapeOf, splitAt, without };
//# sourceMappingURL=tile-tree.js.map
