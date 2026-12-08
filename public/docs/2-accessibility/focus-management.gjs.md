# Focus management

Keyboard users and screen reader users follow the focus.
The focus must always show, and it must always go to a place that makes sense.

## The focus ring

The focus ring has two layers: an inner ring in `--ring-inner-color` and an outer ring in `--ring-color`.
The inner ring inverts with the theme, so the ring shows on light and dark surfaces.
The ring shows on `:focus-visible` only, so a mouse click does not show it.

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

Use the outer ring (`--ring-shadow`) by default.
The outer ring is larger than the element, so every interactive element needs at least `--padding-1` of space between it and a hard edge.

Use the inner ring (`--ring-shadow-inset`) when the outer ring does not show completely:

- Neighbors touch the element, for example joined buttons in a group.
- A container clips the element with `overflow`.
- The element fills its container to the edge, for example a row in a list.

The [InlineConfirmButton](/Docs/5-actions/inline-confirm-button) uses the inner ring on its cancel and confirm buttons.

### Use the inner ring everywhere

Every component draws its ring with `--ring-shadow`.
To use the inner ring for all components, set `--ring-shadow` to the inner ring:

```css
:root {
  --ring-shadow: var(--ring-shadow-inset);
}
```

To change one part of the page, set it on a container instead of `:root`.
The components in the container inherit the inner ring.

Press <kbd>Tab</kbd> to move the focus through the two groups:

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ToggleButton } from "nvp.ui/toggle-button";
import { tracked } from "@glimmer/tracking";

const muted = tracked(false);
const toggleMuted = () => (muted.value = !muted.value);

<template>
  <div class="demo">
    <div class="group">
      <Button>Outer ring</Button>
      <ToggleButton @pressed={{muted.value}} @onClick={{toggleMuted}}>
        Mute
      </ToggleButton>
      <input aria-label="Outer ring" placeholder="Outer ring" />
    </div>

    <div class="group inner-rings">
      <Button>Inner ring</Button>
      <ToggleButton @pressed={{muted.value}} @onClick={{toggleMuted}}>
        Mute
      </ToggleButton>
      <input aria-label="Inner ring" placeholder="Inner ring" />
    </div>
  </div>

  <style>
    @scope {
      .demo {
        display: grid;
        gap: var(--gap-2);
        padding: var(--padding-1);
      }

      .group {
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-2);
      }

      .inner-rings {
        --ring-shadow: var(--ring-shadow-inset);
      }
    }
  </style>
</template>
```

If you use the inner ring everywhere, the `--padding-1` space around interactive elements is not necessary.

### Tokens

| Token                 | Use                                      |
| :-------------------- | :--------------------------------------- |
| `--ring-size`         | the full width of the two rings          |
| `--ring-color`        | the color of the outer layer             |
| `--ring-inner-color`  | the color of the inner layer             |
| `--ring-shadow`       | the ring outside the edge of the element |
| `--ring-shadow-inset` | the ring inside the edge of the element  |

Do not remove or shrink the focus ring.
If a design needs a different ring, change these tokens.

## Where the focus goes

When a component opens or closes, it moves the focus for you.

| Component                                                    | When it opens                      | When it closes                               |
| :----------------------------------------------------------- | :--------------------------------- | :------------------------------------------- |
| [Dialog](/Docs/9-overlays/dialog)                            | into the dialog, or to `autofocus` | to the button that has `focusOnClose`        |
| [Window](/Docs/9-overlays/window)                            | into the window                    | back to where it was, if the focus was in it |
| [InlineConfirmButton](/Docs/5-actions/inline-confirm-button) | to the cancel button               | back to the first-state button               |

## Focus traps

A modal step keeps the focus until the user answers it.
In a [Dialog](/Docs/9-overlays/dialog), the page behind it is inert.
In the confirm step of an [InlineConfirmButton](/Docs/5-actions/inline-confirm-button), <kbd>Tab</kbd> stays between the cancel and confirm buttons.
<kbd>Escape</kbd> always leaves the trap.

## One tab stop per widget

A composite widget, for example a tab list or a toolbar, is one tab stop.
The arrow keys move the focus in the widget.
So <kbd>Tab</kbd> goes past the widget in one press, and a long toolbar does not slow down the user.

- [Tabs](/Docs/4-navigation/tabs): the arrow keys move between the tabs.
- [Toolbar](/Docs/5-actions/button-group): the arrow keys move between all controls, and <kbd>Home</kbd> and <kbd>End</kbd> go to the ends.
- [Menu](/Docs/5-actions/menu): the arrow keys move between the items.

`Toolbar` and `InlineConfirmButton` use [tabster](https://tabster.io).
Call `setupTabster` from `ember-primitives/tabster` once, in the application route.
The [ButtonGroup](/Docs/5-actions/button-group) page shows how.

## In your app

- Keep disabled controls focusable with `aria-disabled`, so the user can read why they are disabled.
  See the [Accessibility](/Docs/2-accessibility/intro) tenets.
- If an action removes the focused element, move the focus to a related element.
  For example, after a delete, move the focus to the next row, or to the list.
  Otherwise the focus goes to the `body`, and the user loses their place.
- Do not move the focus after an event that the user did not start, for example a timer or a network response.
- In a dialog, put `autofocus` on the safest element, for example the cancel button of a destructive action.
