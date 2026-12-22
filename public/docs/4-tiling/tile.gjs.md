# Tile

A panel in a [Tile Tree](/Docs/4-tiling/tile-tree), with a title bar, a body that scrolls, and an optional footer.
For a panel that floats above the page, use a [Floating Window](/Docs/10-overlays/floating-window).

- `@onClose` adds a close button. Escape in the tile calls it too.
- `@maximizable={{false}}` removes the maximize button.
- `@decorations={{false}}` removes the title bar. A thin strip at the top appears on hover, to drag the tile.
- `@size` sets the [size in a new split](/Docs/4-tiling/tile-tree#ask-for-a-size), in percent.
- `@minWidth` and `@minHeight` set a [minimum size](/Docs/4-tiling/tile-tree#keep-a-minimum-size), in pixels, such as `"240px"`.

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

- The tile is a `<section>`, named by its title.
- The maximize button becomes the restore button, and keeps focus.
- Opening a tile does not move focus.
- When a tile closes with focus in it, focus returns to where it was before the tile opened.
- Clicking the title bar moves focus into the tile, so Escape closes it.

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

|        key        | description                             |
| :---------------: | :-------------------------------------- |
|  `[data-tiled]`   | always present                          |
|  `[data-active]`  | the tile that last had focus or a press |
| `[data-dragging]` | present while the tile is dragged       |

### CSS Variables

|            variable            | description                         |
| :----------------------------: | :---------------------------------- |
| `--window-active-border-color` | the border color of the active tile |
