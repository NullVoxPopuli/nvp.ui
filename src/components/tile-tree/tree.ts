import { assert } from "@ember/debug";

/**
 * `horizontal` puts the two halves side by side, `vertical` stacks them.
 */
export type Orientation = "horizontal" | "vertical";

/**
 * The side of a tile that a new or moved tile takes.
 */
export type Zone = "left" | "right" | "top" | "bottom";

/**
 * Where a window moves from its tile, as on the screen.
 */
export type Direction = "left" | "right" | "up" | "down";

/**
 * What the block of a `TileTree` can do with the tile of its window,
 * for example from keyboard shortcuts.
 */
export interface WindowTile {
  /**
   * Moves the window past the next tile in `direction`, as a drag does.
   * With no tile there, the window takes that whole side of the container.
   */
  move(direction: Direction): void;

  /**
   * Moves the focus to the window of the next tile in `direction`,
   * where its focus was the last time.
   */
  focus(direction: Direction): void;

  /**
   * Turns the split of the window a quarter turn clockwise.
   * Side by side becomes one above the other, and back, with the halves swapped.
   */
  rotate(): void;
}

export interface Leaf<T> {
  item: T;
}

/**
 * Each split has two halves, as in a dwindle layout.
 * A tile that leaves gives its space to the other half.
 */
export interface Split<T> {
  /**
   * Stays the same when a change deeper in the tree copies the split,
   * so that the sizes of its two halves stay with it.
   */
  id: number;
  orientation: Orientation;
  first: Tile<T>;
  second: Tile<T>;
}

export type Tile<T> = Leaf<T> | Split<T>;

let lastId = 0;

const nextId = () => ++lastId;

export function isSplit<T>(tile: Tile<T>): tile is Split<T> {
  return "orientation" in tile;
}

export function itemsOf<T>(tile: Tile<T> | null, into: T[] = []): T[] {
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
export function without<T>(tile: Tile<T> | null, item: T): Tile<T> | null {
  if (!tile) return null;
  if (!isSplit(tile)) return tile.item === item ? null : tile;

  const first = without(tile.first, item);
  const second = without(tile.second, item);

  if (!first) return second;
  if (!second) return first;
  if (first === tile.first && second === tile.second) return tile;

  return { ...tile, first, second };
}

/**
 * Splits the tile of `target` in two, and puts `item` on the `zone` side.
 */
export function splitAt<T>(tile: Tile<T>, target: T, item: T, zone: Zone): Tile<T> {
  if (!isSplit(tile)) {
    if (tile.item !== target) return tile;

    const orientation = zone === "left" || zone === "right" ? "horizontal" : "vertical";
    const added = { item };

    const id = nextId();

    return zone === "left" || zone === "top"
      ? { id, orientation, first: added, second: tile }
      : { id, orientation, first: tile, second: added };
  }

  const first = splitAt(tile.first, target, item, zone);
  const second = splitAt(tile.second, target, item, zone);

  if (first === tile.first && second === tile.second) return tile;

  return { ...tile, first, second };
}

/**
 * The split that has the tile of `item` as one of its two halves.
 */
export function parentOf<T>(tile: Tile<T> | null, item: T): Split<T> | undefined {
  if (!tile || !isSplit(tile)) return;

  for (const half of [tile.first, tile.second]) {
    if (!isSplit(half) && half.item === item) return tile;
  }

  return parentOf(tile.first, item) ?? parentOf(tile.second, item);
}

/**
 * Moves the tile of `item` to the `zone` side of the tile of `target`.
 */
export function move<T>(tile: Tile<T> | null, item: T, target: T, zone: Zone): Tile<T> | null {
  if (item === target) return tile;

  const rest = without(tile, item);

  return rest ? splitAt(rest, target, item, zone) : { item };
}

/**
 * The tile of `item` touches the `zone` side of the tree,
 * along all of it.
 */
function spans<T>(tile: Tile<T>, item: T, zone: Zone): boolean {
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
export function toEdge<T>(tile: Tile<T> | null, item: T, zone: Zone): Tile<T> | null {
  if (!tile || spans(tile, item, zone)) return tile;

  const orientation = zone === "left" || zone === "right" ? "horizontal" : "vertical";
  const rest = without(tile, item);

  if (!rest) return tile;

  const moved = { item };
  const id = nextId();

  return zone === "left" || zone === "top"
    ? { id, orientation, first: moved, second: rest }
    : { id, orientation, first: rest, second: moved };
}

/**
 * Turns the split that holds the tile of `item` a quarter turn clockwise.
 * The turned split is a new split, so `turned` can carry its sizes over.
 */
export function rotate<T>(
  tile: Tile<T> | null,
  item: T,
  turned: (from: Split<T>, to: Split<T>) => void,
): Tile<T> | null {
  const split = parentOf(tile, item);

  if (!tile || !split) return tile;

  const to: Split<T> =
    split.orientation === "horizontal"
      ? { id: nextId(), orientation: "vertical", first: split.first, second: split.second }
      : { id: nextId(), orientation: "horizontal", first: split.second, second: split.first };

  turned(split, to);

  return replace(tile, split, to);
}

function replace<T>(tile: Tile<T>, from: Split<T>, to: Split<T>): Tile<T> {
  if (tile === from) return to;
  if (!isSplit(tile)) return tile;

  const first = replace(tile.first, from, to);
  const second = replace(tile.second, from, to);

  if (first === tile.first && second === tile.second) return tile;

  return { ...tile, first, second };
}

/**
 * The size of the tile of `item`, in a box of `width` by `height`,
 * when each split shares its space equally.
 * The handles between the halves do not count.
 */
export function shapeOf<T>(
  tile: Tile<T>,
  item: T,
  width: number,
  height: number,
): { width: number; height: number } | undefined {
  if (!isSplit(tile)) return tile.item === item ? { width, height } : undefined;

  const half =
    tile.orientation === "horizontal"
      ? { width: width / 2, height }
      : { width, height: height / 2 };

  return (
    shapeOf(tile.first, item, half.width, half.height) ??
    shapeOf(tile.second, item, half.width, half.height)
  );
}

/**
 * The tiles and their sizes, as JSON.
 * A window is the index of its item in `@tiles`.
 * A split has its orientation, and the sizes of its two halves in percent.
 */
export type WindowLayout =
  | number
  | {
      orientation: Orientation;
      sizes: readonly [number, number];
      first: WindowLayout;
      second: WindowLayout;
    };

export function save<T>(
  tile: Tile<T>,
  keyOf: (item: T) => number,
  sizesOf: (split: Split<T>) => [number, number],
): WindowLayout {
  if (!isSplit(tile)) return keyOf(tile.item);

  return {
    orientation: tile.orientation,
    sizes: sizesOf(tile),
    first: save(tile.first, keyOf, sizesOf),
    second: save(tile.second, keyOf, sizesOf),
  };
}

function isSize(value: unknown): value is number {
  return typeof value === "number" && Number.isFinite(value) && value >= 0;
}

function indexesOf(saved: unknown, into: number[] = []): number[] {
  if (typeof saved === "number") {
    into.push(saved);
  } else if (typeof saved === "object" && saved !== null) {
    const { first, second } = saved as Record<string, unknown>;

    indexesOf(first, into);
    indexesOf(second, into);
  }

  return into;
}

function repeatedIn(saved: unknown): number[] {
  const indexes = indexesOf(saved);

  return Array.from(new Set(indexes.filter((index, at) => indexes.indexOf(index) !== at)));
}

/**
 * A saved layout can come from storage that an older version wrote,
 * so anything that is not a layout is no tile.
 * An index with no item is no tile, and the other half of its split takes its place.
 * A window has one tile, so in development, an index that comes twice is an error.
 */
export function restore<T>(
  saved: unknown,
  itemFor: (index: number) => T | undefined,
  setSizes: (split: Split<T>, sizes: [number, number]) => void,
): Tile<T> | null {
  assert(
    `A layout of <TileTree> has the same window in more than one tile, at index ${repeatedIn(saved).join(", ")}. Each index of @tiles can be in a layout once.`,
    repeatedIn(saved).length === 0,
  );

  return tileFrom(saved, itemFor, setSizes);
}

function tileFrom<T>(
  saved: unknown,
  itemFor: (index: number) => T | undefined,
  setSizes: (split: Split<T>, sizes: [number, number]) => void,
): Tile<T> | null {
  if (typeof saved === "number") {
    const item = itemFor(saved);

    return item === undefined ? null : { item };
  }

  if (typeof saved !== "object" || saved === null) return null;

  const { orientation, sizes, first, second } = saved as Record<string, unknown>;

  if (orientation !== "horizontal" && orientation !== "vertical") return null;

  const restoredFirst = tileFrom(first, itemFor, setSizes);
  const restoredSecond = tileFrom(second, itemFor, setSizes);

  if (!restoredFirst) return restoredSecond;
  if (!restoredSecond) return restoredFirst;

  const split: Split<T> = {
    id: nextId(),
    orientation,
    first: restoredFirst,
    second: restoredSecond,
  };

  if (Array.isArray(sizes) && sizes.length === 2 && isSize(sizes[0]) && isSize(sizes[1])) {
    setSizes(split, [sizes[0], sizes[1]]);
  }

  return split;
}
