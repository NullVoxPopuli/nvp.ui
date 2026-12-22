# Focus management

What nvp.ui does with keyboard focus, and what your app must do.

## The focus ring

The focus ring has an inner ring in `--ring-inner-color` and an outer ring in `--ring-color`, so it is visible on light and dark surfaces.
It appears on `:focus-visible` only, not on a mouse click.

Press <kbd>Tab</kbd> to move through these buttons:

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";

<template>
  <div class="demo">
    <Button>Outer ring</Button>
    <Button class="inner">Inner ring</Button>
  </div>

  <style>
    @scope {
      .demo {
        display: flex;
        gap: var(--gap-2);
        padding: var(--padding-1);
      }

      .demo > .inner.nvp__button:focus-visible {
        box-shadow: var(--ring-shadow-inset);
      }
    }
  </style>
</template>
```

### Outer or inner ring

Use `--ring-shadow` by default. It draws outside the element, so leave at least `--padding-1` of space around the element.

Use `--ring-shadow-inset` where the outer ring would be covered or clipped:

- joined buttons in a group
- elements in a container with `overflow`
- rows that fill the width of a list

### Tokens

| Token                 | Use                                |
| :-------------------- | :--------------------------------- |
| `--ring-size`         | the total width of both rings      |
| `--ring-color`        | the outer ring color               |
| `--ring-inner-color`  | the inner ring color               |
| `--ring-shadow`       | a `box-shadow` outside the element |
| `--ring-shadow-inset` | a `box-shadow` inside the element  |

Do not remove or shrink the ring. To restyle it, change these tokens.

## Where the focus goes

These components move focus for you:

| Component                                                    | When it opens                                  | When it closes                              |
| :----------------------------------------------------------- | :--------------------------------------------- | :------------------------------------------ |
| [Dialog](/Docs/10-overlays/dialog)                           | into the dialog, or to the `autofocus` element | to the button that has `focusOnClose`       |
| [FloatingWindow](/Docs/10-overlays/floating-window)          | into the window                                | to where it was, if focus was in the window |
| [Tile](/Docs/4-tiling/tile)                                  | does not move                                  | to where it was, if focus was in the tile   |
| [InlineConfirmButton](/Docs/6-actions/inline-confirm-button) | to the cancel button                           | to the original button                      |

## Focus traps

A [Dialog](/Docs/10-overlays/dialog) and the confirm step of an [InlineConfirmButton](/Docs/6-actions/inline-confirm-button) keep focus until the user answers.
<kbd>Escape</kbd> always leaves the trap.

## One tab stop per widget

[Tabs](/Docs/5-navigation/tabs), [Toolbar](/Docs/6-actions/toolbar), [Menu](/Docs/6-actions/menu), and [FileTree](/Docs/5-navigation/file-tree) are one tab stop each. The arrow keys move focus inside them.

Arrow keys and focus traps need [tabster](/Docs/1-get-started/intro#set-up).

## In your app

- Disable controls with `aria-disabled`, not `disabled`, so they stay focusable and can explain why.
  See the [Accessibility](/Docs/2-accessibility/intro) tenets.
- When an action removes the focused element, move focus to a related one. For example, after a delete, focus the next row or the list. Otherwise focus falls back to `<body>`.
- Do not move focus in response to something the user did not start, such as a timer or a network response.
- In a destructive dialog, put `autofocus` on the cancel button.
