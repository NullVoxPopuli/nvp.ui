# Window Container

Tiles the windows in it, as a tiling window manager does.
Each [Window](/Docs/9-overlays/window) fills a tile, and the tiles fill the container.

- A new window splits the window with the focus, along its longer side.
- Drag the gap between two tiles to resize them.
- Drag a title bar onto another tile to move the window there. It takes the side of that tile that is nearest to the pointer.
- When a window closes, the other half of its split takes the space.

You own the list of windows. The container renders its block once for each item, and you remove an item in `@onClose`.

This demo keeps its windows, their text, and the layout after a reload.
"Full screen" gives the tiles the whole screen.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Window } from "nvp.ui/window";
import { WindowContainer } from "nvp.ui/window-container";
import { trackedArray } from "@ember/reactive/collections";
import { tracked } from "@glimmer/tracking";

<template>
  <div class="tiles-demo" {{on "fullscreenchange" syncFullScreen}}>
    <div class="tiles-demo__bar">
      <Button @onClick={{open}}>New window</Button>
      <Button @onClick={{reset}}>Reset</Button>
      <Button @onClick={{toggleFullScreen}}>
        {{if isFullScreen.value "Exit full screen" "Full screen"}}
      </Button>
    </div>

    <WindowContainer
      @windows={{windows}}
      @storageKey="nvp.ui/window-container-demo/layout"
      class="tiles-demo__tiles"
      as |item|
    >
      <Window @title={{item.title}} @onClose={{fn close item}}>
        <textarea
          aria-label="Text of {{item.title}}"
          value={{item.text}}
          {{on "input" (fn saveText item)}}
        ></textarea>
      </Window>
    </WindowContainer>
  </div>

  <style>
    .tiles-demo {
      display: flex;
      flex-direction: column;
      gap: var(--gap-2);
      height: 28rem;
    }

    .tiles-demo:fullscreen {
      box-sizing: border-box;
      height: 100%;
      padding: var(--padding-2);
      background: var(--color-page-background);
    }

    .tiles-demo__bar {
      display: flex;
      gap: var(--gap-2);
    }

    .tiles-demo__tiles {
      flex: 1 1 auto;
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

const open = () => {
  windows.push(next());
  store();
};
const close = (item) => {
  windows.splice(windows.indexOf(item), 1);
  store();
};
const reset = () => {
  windows.splice(0, windows.length, next(), next());
  store();
};

const isFullScreen = tracked(false);
const syncFullScreen = (event) =>
  (isFullScreen.value = document.fullscreenElement === event.currentTarget);
const toggleFullScreen = (event) => {
  if (document.fullscreenElement) {
    document.exitFullscreen();
  } else {
    event.currentTarget.closest(".tiles-demo").requestFullscreen();
  }
};

/** Keeps the windows and their text after a reload. The container keeps only the layout. */
const STORAGE_KEY = "nvp.ui/window-container-demo";
const NAMES = ["Editor", "Terminal", "Logs", "Notes", "Preview", "Tests"];

function load() {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "null") ?? {};
  } catch {
    return {};
  }
}

const saved = load();
let count = saved.count ?? 0;

const next = () => ({ id: String(count), title: NAMES[count++ % NAMES.length], text: "" });
const windows = trackedArray(saved.windows ?? [next(), next()]);

function store() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify({ count, windows: Array.from(windows) }));
  } catch {
    /* Private windows can block storage. The demo still works. */
  }
}

const saveText = (item, event) => {
  item.text = event.target.value;
  store();
};
```

## Keep the layout after a reload

Give `@storageKey` a name. The container saves the tiles and their sizes in `localStorage` under that name, after each change.

```hbs
<WindowContainer @windows={{windows}} @storageKey="my-app/tiles" as |item|>
```

The layout knows a window by its index in `@windows`.
You keep the list of windows yourself, in the same order, as the demo does.

- The container reads the layout once, when it renders the first time.
- An item with an index that is not in the layout splits a tile, as a new window does.
- An index in the layout with no item leaves no tile. The other half of its split takes the space.
- A layout that the container cannot read, such as one from an older version, is ignored.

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
