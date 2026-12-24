# Floating Window

A window that doesn't block the page. You can have as many open as you want, and still use the page behind them.

Drag the title bar to move a window, or drag an edge or corner to resize it (they light up when the pointer gets close). Clicking or focusing a window brings it to the front.

A window is open for as long as it's rendered, so you own the list of windows, and remove one in `@onClose`.

If the user has to answer something before they continue, use a [Dialog](/Docs/10-overlays/dialog). If you want windows side by side in the page, use a [Tile Tree](/Docs/4-tiling/tile-tree) of [Tiles](/Docs/4-tiling/tile).

Since the user can resize the window, its content should be fully responsive. Use sizes that follow the window, like percent, flex, and grid, rather than fixed widths. If the layout needs to change at a certain width, use a container query on your own wrapper with `container-type: inline-size`, rather than a viewport media query.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { FloatingWindow } from "nvp.ui/floating-window";
import { trackedArray } from "@ember/reactive/collections";

const windows = trackedArray();
let count = 0;

const open = () => windows.push({ id: ++count, title: `Note ${count}` });
const close = (note) => windows.splice(windows.indexOf(note), 1);

<template>
  <Button @onClick={{open}}>New note</Button>

  {{#each windows as |note|}}
    <FloatingWindow @title={{note.title}} @onClose={{fn close note}}>
      <textarea aria-label="Text of {{note.title}}" rows="4"></textarea>
    </FloatingWindow>
  {{/each}}

  <style>
    .nvp__window textarea {
      box-sizing: border-box;
      width: 100%;
      font: inherit;
    }
  </style>
</template>
```

## A footer

The `:footer` block is for actions at the bottom of the window.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { FloatingWindow } from "nvp.ui/floating-window";
import { tracked } from "@glimmer/tracking";

const isOpen = tracked(false);
const show = () => (isOpen.value = true);
const hide = () => (isOpen.value = false);

<template>
  <Button @onClick={{show}}>Show the color picker</Button>

  {{#if isOpen.value}}
    <FloatingWindow @title="Colors" @onClose={{hide}}>
      <:default>
        <input type="color" aria-label="Color" value="#3b82f6" />
      </:default>

      <:footer>
        <Button @onClick={{hide}}>Done</Button>
      </:footer>
    </FloatingWindow>
  {{/if}}
</template>
```

## No decorations

`@decorations={{false}}` removes the title bar, for windows that only have one thing in them, such as a [command palette](/Docs/7-input/search#in-a-window).
This also removes the close button, but Escape still calls `@onClose`, and `@title` is still the accessible name. To move the window, drag the thin strip that shows at the top when the pointer is over the window.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { FloatingWindow } from "nvp.ui/floating-window";
import { tracked } from "@glimmer/tracking";

const isOpen = tracked(false);
const show = () => (isOpen.value = true);
const hide = () => (isOpen.value = false);

<template>
  <Button @onClick={{show}}>Write a sticky note</Button>

  {{#if isOpen.value}}
    <FloatingWindow @title="Sticky note" @decorations={{false}} @onClose={{hide}}>
      <:default>
        <textarea aria-label="Text of the sticky note" rows="4"></textarea>
      </:default>

      <:footer>
        <Button @onClick={{hide}}>Done</Button>
      </:footer>
    </FloatingWindow>
  {{/if}}
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The window is a non-modal `<dialog>`, and its title is the accessible name.
- When a window opens, the focus moves into it. If the focus is in the window when it closes, the focus goes back to where it was before.
- Pressing Escape while the focus is in a window calls `@onClose`.
- The front window has `[data-active]`, a darker title bar, and a larger shadow.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/floating-window/component"
    @name="FloatingWindowSignature"
  />
</template>
```

### State Attributes

|        key        | description                                 |
| :---------------: | :------------------------------------------ |
|  `[data-active]`  | the window is in front of the other windows |
| `[data-dragging]` | a pointer drags the window now              |
| `[data-resizing]` | a pointer resizes the window now            |
| `[data-resized]`  | the window has the size of the last resize  |

### CSS Variables

|                variable                | description                                                            |
| :------------------------------------: | :--------------------------------------------------------------------- |
|            `--window-width`            | the width of the window. Default `24rem`                               |
|          `--window-min-width`          | the smallest width of a resize. Default `12rem`                        |
|         `--window-min-height`          | the smallest height of a resize. Default `8rem`                        |
|        `--window-resize-reach`         | how far from the edge the pointer can start a resize. Default `0.5rem` |
|   `--window-resize-highlight-color`    | the color of the edge or corner under the pointer                      |
|   `--window-resize-highlight-width`    | the width of that highlight. Default `3px`                             |
|           `--window-z-index`           | the z-index of the back window. Default `100`                          |
|        `--window-cascade-step`         | how far each new window moves down and right. Default `1.5rem`         |
|         `--window-background`          | the color of the window                                                |
|        `--window-border-color`         | the color of the border and the title bar line                         |
|    `--window-title-bar-background`     | the color of the title bar                                             |
| `--window-active-title-bar-background` | the color of the title bar of the front window                         |
|           `--window-shadow`            | the shadow                                                             |
|        `--window-active-shadow`        | the shadow of the front window                                         |
