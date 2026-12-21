# Tile

A window that fills a tile of a [Tile Tree](/Docs/4-tiling/tile-tree).
It has a title bar, a body that scrolls, and an optional footer, as a [Floating Window](/Docs/10-overlays/floating-window) does.
It is part of the page layout: it does not float, and it does not take the focus when it renders.

- Drag the title bar onto another tile to move the tile there.
- With `@decorations={{false}}`, there is no title bar. A thin strip at the top shows on hover, and a drag on it moves the tile.
- With `@onClose`, the title bar has a close button, and Escape in the tile calls it.
- The maximize button in the title bar makes the tile cover the whole Tile Tree. In its place, the restore button puts the tile back. With `@maximizable={{false}}`, the tile has no maximize button.
- `@size` asks for a part of a new split, in percent. See [Ask for a size](/Docs/4-tiling/tile-tree#ask-for-a-size).
- `@minWidth` and `@minHeight` keep the tile at least that many pixels, such as `"240px"`. See [Keep a minimum size](/Docs/4-tiling/tile-tree#keep-a-minimum-size).

```gjs live preview no-shadow
import { Tile, TileTree } from "nvp.ui/tile-tree";
import { trackedArray } from "@ember/reactive/collections";

const notes = trackedArray(["Groceries", "Ideas"]);
const close = (note) => notes.splice(notes.indexOf(note), 1);

<template>
  <TileTree @tiles={{notes}} style="height: 16rem" as |note|>
    <Tile @title={{note}} @onClose={{fn close note}}>
      <p>The notes for {{note}}.</p>
    </Tile>
  </TileTree>
</template>
```

Outside a Tile Tree, a tile renders in place.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The tile is a `<section>`, a region of the page. Its title is the accessible name.
- The maximize button and the restore button are one button with a new name, "Maximize" or "Restore", so the focus stays on it.
- A tile does not take the focus when it renders, so an `autofocus` field in the page keeps it.
- When a tile closes with the focus in it, the focus goes back to where it was before the tile opened.
- The tile with the focus has `[data-active]` and a colored border.
- A press on the title bar moves the focus into the tile, so Escape closes it.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/tile-tree/tile"
    @name="TileSignature"
  />
</template>
```

### State Attributes

|        key        | description                                   |
| :---------------: | :-------------------------------------------- |
|  `[data-tiled]`   | always on a tile                              |
|  `[data-active]`  | the tile has the focus, or got the last press |
| `[data-dragging]` | a pointer drags the tile to another place now |

### CSS Variables

|            variable            | description                       |
| :----------------------------: | :-------------------------------- |
| `--window-active-border-color` | the border of the tile with focus |
