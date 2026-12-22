# Floating Window

A non-modal window that floats over the page. Several can be open at once.
Drag the title bar to move it, or an edge or a corner to resize it.

You own the list of windows. A window is open while it renders, and you remove it in `@onClose`.

- For a question that the user must answer first, use a [Dialog](/Docs/10-overlays/dialog).
- For panels side by side in the page, use a [Tile Tree](/Docs/4-tiling/tile-tree).

The user can resize the window, so make its content responsive.
Use a container query on your own wrapper (`container-type: inline-size`), not a viewport media query.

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

The `:footer` block renders at the bottom of the window.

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

`@decorations={{false}}` removes the title bar and the close button, for example for a [command palette](/Docs/7-input/search#in-a-window).
To move the window, drag the strip that appears at the top on hover.
`@title` is still the accessible name, and Escape still calls `@onClose`.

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

- The window is a non-modal `<dialog>`, named by its title.
- Focus moves into the window when it opens. If the window closes with focus in it, focus returns to where it was before.
- Escape calls `@onClose` of the window that has focus.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/floating-window"
    @name="FloatingWindowSignature"
  />
</template>
```

### State Attributes

|        key        | description                               |
| :---------------: | :---------------------------------------- |
|  `[data-active]`  | the front window                          |
| `[data-dragging]` | present while the window is dragged       |
| `[data-resizing]` | present while the window is resized       |
| `[data-resized]`  | present after the user resizes the window |

### CSS Variables

|                variable                | description                                                    |
| :------------------------------------: | :------------------------------------------------------------- |
|            `--window-width`            | the initial width. Default: `24rem`                            |
|          `--window-min-width`          | the minimum width. Default: `12rem`                            |
|         `--window-min-height`          | the minimum height. Default: `8rem`                            |
|        `--window-resize-reach`         | how far from the edge a resize can start. Default: `0.5rem`    |
|   `--window-resize-highlight-color`    | the color of the edge or corner on hover                       |
|   `--window-resize-highlight-width`    | the width of that highlight. Default: `3px`                    |
|           `--window-z-index`           | the z-index of the back window. Default: `100`                 |
|        `--window-cascade-step`         | the offset of each new window from the last. Default: `1.5rem` |
|         `--window-background`          | the background                                                 |
|        `--window-border-color`         | the color of the border and the line under the title bar       |
|    `--window-title-bar-background`     | the background of the title bar                                |
| `--window-active-title-bar-background` | the background of the title bar of the front window            |
|           `--window-shadow`            | the shadow                                                     |
|        `--window-active-shadow`        | the shadow of the front window                                 |
