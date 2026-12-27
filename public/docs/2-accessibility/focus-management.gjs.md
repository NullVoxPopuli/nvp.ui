# Focus management

Keyboard and screen-reader users get around by following the focus, so it needs to always be visible, and always go somewhere that makes sense.

## The focus ring

The focus ring has two layers: an inner ring in `--ring-inner-color`, and an outer ring in `--ring-color`. The inner ring inverts with the theme, which is what makes the ring visible on both light and dark surfaces.

The ring is only for `:focus-visible`, so clicking with a mouse doesn't show it.

Press <kbd>Tab</kbd> to move the focus through these buttons:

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

Use the outer ring (`--ring-shadow`) by default. It's larger than the element, so every interactive element needs at least `--padding-1` of space between it and any hard edge.

Use the inner ring (`--ring-shadow-inset`) when part of the outer ring would be hidden:

- something is touching the element, like joined buttons in a group
- a container clips the element with `overflow`
- the element fills its container to the edge, like a row in a list

For example, [InlineConfirmButton](/Docs/6-actions/inline-confirm-button) uses the inner ring on its cancel and confirm buttons.

### Tokens

| Token                 | Use                                      |
| :-------------------- | :--------------------------------------- |
| `--ring-size`         | the full width of the two rings          |
| `--ring-color`        | the color of the outer layer             |
| `--ring-inner-color`  | the color of the inner layer             |
| `--ring-shadow`       | the ring outside the edge of the element |
| `--ring-shadow-inset` | the ring inside the edge of the element  |

Don't remove or shrink the focus ring. If a design needs a different ring, change these tokens.

## Where the focus goes

Components move the focus for you when they open or close.

| Component                                                    | When it opens                      | When it closes                               |
| :----------------------------------------------------------- | :--------------------------------- | :------------------------------------------- |
| [Dialog](/Docs/10-overlays/dialog)                           | into the dialog, or to `autofocus` | to the button that has `focusOnClose`        |
| [Drawer](/Docs/10-overlays/drawer)                           | into the drawer, or to `autofocus` | to the button that has `focusOnClose`        |
| [FloatingWindow](/Docs/10-overlays/floating-window)          | into the window                    | back to where it was, if the focus was in it |
| [Tile](/Docs/4-tiling/tile)                                  | does not move it                   | back to where it was, if the focus was in it |
| [InlineConfirmButton](/Docs/6-actions/inline-confirm-button) | to the cancel button               | back to the first-state button               |

## Focus traps

A modal step keeps the focus until the user answers it. For a [Dialog](/Docs/10-overlays/dialog) or a [Drawer](/Docs/10-overlays/drawer), that means the page behind it is inert, and for the confirm step of an [InlineConfirmButton](/Docs/6-actions/inline-confirm-button), <kbd>Tab</kbd> only moves between the cancel and confirm buttons.

<kbd>Escape</kbd> always gets you out.

## One tab stop per widget

A widget made up of many controls, like a tab list or a toolbar, is a single tab stop, and the arrow keys move the focus within it. This way, <kbd>Tab</kbd> gets past the whole widget in one press, no matter how long the toolbar is.

- [Tabs](/Docs/5-navigation/tabs): the arrow keys move between the tabs
- [Toolbar](/Docs/6-actions/toolbar): the arrow keys move between all the controls, and <kbd>Home</kbd> and <kbd>End</kbd> go to the ends
- [Menu](/Docs/6-actions/menu): the arrow keys move between the items

These, as well as the focus trap in `InlineConfirmButton`, need [tabster](https://tabster.io) to be [set up](/Docs/1-get-started/intro#set-up).

## In your app

- Keep disabled controls focusable with `aria-disabled`, so that people can find out _why_ they're disabled. See the [Accessibility](/Docs/2-accessibility/intro) tenets.
- If an action removes the focused element, move the focus to something related. For example, after deleting a row, move the focus to the next row, or to the list.
  Otherwise the focus goes to the `body`, and the user loses their place.
- Don't move the focus because of something the user didn't do, like a timer or a network response.
- In a dialog, put `autofocus` on the safest element, such as the cancel button when the action is destructive.
