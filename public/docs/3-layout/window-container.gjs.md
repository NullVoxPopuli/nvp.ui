# Window Container

Tiles the windows in it, as a tiling window manager does.
Each [Window](/Docs/9-overlays/window) fills a tile, and the tiles fill the container.

- A new window splits the window with the focus, along its longer side.
- Drag the gap between two tiles to resize them.
- Drag a title bar onto another tile to move the window there. It takes the side of that tile that is nearest to the pointer.
- When a window closes, the other half of its split takes the space.

You own the list of windows. The container renders its block once for each item, and you remove an item in `@onClose`.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Window } from "nvp.ui/window";
import { WindowContainer } from "nvp.ui/window-container";
import { trackedArray } from "@ember/reactive/collections";

const NAMES = ["Editor", "Terminal", "Logs", "Notes", "Preview", "Tests"];
let count = 0;

const next = () => ({ title: NAMES[count++ % NAMES.length] });
const windows = trackedArray([next(), next()]);

const open = () => windows.push(next());
const close = (item) => windows.splice(windows.indexOf(item), 1);

<template>
  <Button @onClick={{open}}>New window</Button>

  <WindowContainer @windows={{windows}} class="tiles-demo" as |item|>
    <Window @title={{item.title}} @onClose={{fn close item}}>
      <textarea aria-label="Text of {{item.title}}"></textarea>
    </Window>
  </WindowContainer>

  <style>
    .tiles-demo {
      height: 24rem;
      margin-top: var(--gap-2);
      border: var(--border-width) var(--border-style) var(--border-color);
      border-radius: var(--radius);
    }

    .tiles-demo textarea {
      box-sizing: border-box;
      width: 100%;
      height: 100%;
      font: inherit;
      resize: none;
    }
  </style>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- Each window is a non-modal `<dialog>`, as outside of a container. Its title is the accessible name.
- The gaps between the tiles are window splitters (`role="separator"`). With the focus on one, the arrow keys resize the tiles, and Home and End move the gap to its limits.
- `@resizeLabel` is the accessible name of the gaps. Default: "Resize windows".
- The window with the focus has `[data-active]` and a colored border.
- Only a pointer drag moves a window to another tile.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/window-container"
    @name="WindowContainerSignature"
  />
</template>
```

### State Attributes

|        key        | element                        | description                                     |
| :---------------: | :----------------------------- | :---------------------------------------------- |
|  `[data-tiled]`   | `.nvp__window`                 | the window fills a tile of a container          |
|  `[data-active]`  | `.nvp__window`                 | the window has the focus, or got the last press |
| `[data-dragging]` | `.nvp__window`                 | a pointer drags the window to another tile now  |
|   `[data-zone]`   | `.nvp__window-container__drop` | the side of the tile that the window takes      |

### CSS Variables

|             variable              | description                                            |
| :-------------------------------: | :----------------------------------------------------- |
|     `--window-container-gap`      | the gap around and between the tiles. Default `0.5rem` |
| `--window-container-handle-color` | the line in a gap under the pointer, or with the focus |
|  `--window-container-drop-color`  | the preview of where a moved window goes               |
|  `--window-active-border-color`   | the border of the tiled window with the focus          |
