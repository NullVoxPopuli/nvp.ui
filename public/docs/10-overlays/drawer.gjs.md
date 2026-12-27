# Drawer

A modal panel that slides in from an edge of the screen, with a title bar, a body, and an optional footer. On a touch screen, you can swipe it closed.

It's a styled [`MobileDrawer` from ember-mobile-drawer](https://github.com/nickschot/ember-mobile-drawer), which provides the gestures and the spring animation. You use it the same way as [Dialog](/Docs/10-overlays/dialog).

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Drawer } from "nvp.ui/drawer";

<template>
  <Drawer as |d|>
    <Button {{d.focusOnClose}} @onClick={{d.open}}>Show dependencies</Button>

    <d.Drawer @title="Dependencies">
      <:default>
        <ul>
          <li>ember-source</li>
          <li>ember-primitives</li>
          <li>reactiveweb</li>
        </ul>
      </:default>

      <:footer as |f|>
        <Button @onClick={{f.close}}>Done</Button>
      </:footer>
    </d.Drawer>
  </Drawer>
</template>
```

## Placement

`@placement` is the edge that the drawer comes from: `"bottom"` (the default), `"top"`, `"left"`, or `"right"`. You swipe it back towards that edge to close it.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Drawer } from "nvp.ui/drawer";

const placements = ["left", "right", "top", "bottom"];

<template>
  <div class="placements">
    {{#each placements as |placement|}}
      <Drawer as |d|>
        <Button {{d.focusOnClose}} @onClick={{d.open}}>{{placement}}</Button>

        <d.Drawer @title="Filters" @placement={{placement}}>
          <p>This drawer comes from the {{placement}}.</p>
        </d.Drawer>
      </Drawer>
    {{/each}}
  </div>

  <style>
    .placements {
      display: flex;
      flex-wrap: wrap;
      gap: 0.5rem;
    }
  </style>
</template>
```

## Snap points

By default, the drawer is as large as its content. With `@snapPoints`, it can stop at more than one size. Each is a number of pixels, a percentage of the screen, or `"content"`.

The drawer opens at the first one. Swipe to move between them, or click the grabber. When the content is too tall, it scrolls once the drawer is at its largest size.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Drawer } from "nvp.ui/drawer";

const sizes = ["50%", "100%"];
const lines = Array.from({ length: 40 }, (_, i) => `Line ${i + 1}`);

<template>
  <Drawer as |d|>
    <Button {{d.focusOnClose}} @onClick={{d.open}}>Show the log</Button>

    <d.Drawer @title="Build log" @snapPoints={{sizes}}>
      <ol>
        {{#each lines as |line|}}
          <li>{{line}}</li>
        {{/each}}
      </ol>
    </d.Drawer>
  </Drawer>
</template>
```

At a size smaller than the largest one, the end of the drawer is past the edge of the screen, and so is the footer. Put actions that must always be visible in the body, near the top.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

The drawer follows the [WAI-ARIA dialog (modal) pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/):

- The focus moves into the drawer when it opens. To choose which element gets the focus, put `autofocus` on it.
- The page behind the drawer is inert, so <kbd>Tab</kbd> stays in the drawer.
- <kbd>Escape</kbd> closes the drawer, and so does a click on the backdrop.
- When the drawer closes, the focus goes back to the button that has `focusOnClose`.

The heading in the title bar is the accessible name of the drawer (`aria-labelledby`). The close button is named "Close", which you can change with `@closeLabel`.

Swiping works with touch and pen, and not with a mouse. Everything it does also works without it: the close button closes the drawer, and with more than one snap point, the grabber is a button that moves to the next size.

With `prefers-reduced-motion`, the drawer opens and closes without the animation.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/drawer" @name="Signature" />
</template>
```

### The yielded `Drawer`

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/drawer"
    @name="DrawerContentSignature"
  />
</template>
```

### CSS Variables

|         variable          | description                                          |
| :-----------------------: | :--------------------------------------------------- |
|     `--drawer-width`      | the width of a left or right drawer. Default `22rem` |
|     `--drawer-radius`     | the corners away from the edge of the screen         |
|   `--drawer-background`   | the color of the drawer                              |
|  `--drawer-border-color`  | the border and the divider lines                     |
| `--drawer-backdrop-color` | the color over the page behind the drawer            |
