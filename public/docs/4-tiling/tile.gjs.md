# Tile

A window that fills a tile of a [Tile Tree](/Docs/4-tiling/tile-tree).
Like a [Floating Window](/Docs/10-overlays/floating-window), it has a title bar, a body that scrolls, and an optional footer. The difference is that a tile is part of the page's layout, so it doesn't float, and it doesn't take the focus when it renders.

- Drag the title bar onto another tile to move the tile there.
- `@decorations={{false}}` removes the title bar. Instead, there's a thin strip at the top that shows on hover, which you can drag to move the tile.
- `@onClose` adds a close button to the title bar, and is also called by pressing Escape in the tile.
- The maximize button makes the tile cover the whole Tile Tree, and turns into a restore button, which puts the tile back. `@maximizable={{false}}` removes it.
- `@size` asks for a percentage of a new split. See [Ask for a size](/Docs/4-tiling/tile-tree#ask-for-a-size).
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

Outside of a Tile Tree, a tile renders in place.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The tile is a `<section>`, which is a region of the page, and its title is the accessible name.
- Maximize and restore are the same button with a different name, so the focus stays on it.
- A tile doesn't take the focus when it renders, so an `autofocus` field elsewhere on the page keeps it.
- When a tile closes while the focus is in it, the focus goes back to where it was before the tile opened.
- The tile with the focus has `[data-active]` and a colored border.
- Pressing the title bar moves the focus into the tile, so that Escape closes it.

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
