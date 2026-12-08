# InlineConfirmButton

A button for a destructive or important action.
The first click does not run the action.
The button stays where it is, and a cancel button and a confirm button slide out from behind it, joined in one [ButtonGroup](/Docs/5-actions/button-group).
The confirm button is the farthest from the first click.
Nothing next to the button moves.

```gjs live preview no-shadow
import { InlineConfirmButton } from "nvp.ui/inline-confirm-button";
import { tracked } from "@glimmer/tracking";

const count = tracked(0);
const increment = () => count.value++;

<template>
  <InlineConfirmButton
    @confirmVariant="primary"
    @confirmLabel="Increment"
    @successLabel="Incremented"
    @onConfirm={{increment}}
  >Increment</InlineConfirmButton>

  <p>The count is {{count.value}}.</p>
</template>
```

## Icon-only button

A button that shows only an icon gets its accessible name from `@label`.
Each file is a chip, with its remove button right after its name.
The cancel and confirm buttons slide out from the icon over the name,
so the other chips do not move.

`@onConfirm` returns a promise here.
Both buttons are disabled, and `@pendingLabel` shows, until the promise settles.
The chip then goes away, so there is no success message.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { InlineConfirmButton } from "nvp.ui/inline-confirm-button";
import { trackedArray } from "@ember/reactive/collections";

const files = trackedArray(["index.gjs", "styles.css", "README.md"]);

const remove = (name) => async () => {
  await new Promise((resolve) => setTimeout(resolve, 1000));

  files.splice(files.indexOf(name), 1);
};

const reset = () => files.splice(0, files.length, "index.gjs", "styles.css", "README.md");

<template>
  <ul class="demo-files">
    {{#each files as |name|}}
      <li>
        {{name}}
        <InlineConfirmButton
          class="demo-remove"
          @variant="bare"
          @label="Remove {{name}}"
          @tooltip="Remove {{name}}"
          @confirmLabel="Remove"
          @pendingLabel="Removing…"
          @onConfirm={{remove name}}
        >✕</InlineConfirmButton>
      </li>
    {{/each}}
  </ul>

  <Button @onClick={{reset}}>Reset the demo</Button>

  <style>
    .demo-files {
      display: flex;
      flex-wrap: wrap;
      gap: 0.5rem;
      padding: 0;
      list-style: none;
    }

    /* The remove button is a smaller pill inside the end of the chip,
       so its hover and focus styles follow the round end. */
    .demo-files li {
      --button-border-radius: 999px;

      display: inline-flex;
      align-items: center;
      gap: 0.25rem;
      padding: 0.125rem;
      padding-inline-start: 0.75rem;
      border: 1px solid color-mix(in oklab, currentColor 25%, transparent);
      border-radius: 999px;
    }

    /* The focus ring uses --radius. */
    .demo-remove {
      --radius: 999px;
    }
  </style>
</template>
```

## In a toolbar

The first-state button keeps its place while the confirm step shows.
The buttons next to it do not move.
With `@align="start"`, the confirm and cancel buttons slide out over the buttons after it.
If there is no room on that side, they slide the other way.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { InlineConfirmButton } from "nvp.ui/inline-confirm-button";

const discard = () => {};

<template>
  <div style="display: flex; gap: 0.5rem; align-items: center;">
    <InlineConfirmButton @align="start" @confirmLabel="Discard" @onConfirm={{discard}}>Discard
      changes</InlineConfirmButton>
    <Button>Preview</Button>
    <Button @variant="primary">Save</Button>
  </div>
</template>
```

## After success

When `@onConfirm` succeeds, the tab shows `@successLabel` ("Done" by default) with a check mark for one second.
Then the first state comes back.
For a result that the user must see, show a [Toast](/Docs/8-feedback/toast) too.

```gjs live preview no-shadow
import { InlineConfirmButton } from "nvp.ui/inline-confirm-button";
import { Toast, Toaster } from "nvp.ui/toast";
import { trackedArray } from "@ember/reactive/collections";

const toasts = trackedArray();
let count = 0;

const notify = (text) => toasts.push({ id: ++count, text });
const remove = (toast) => toasts.splice(toasts.indexOf(toast), 1);

const merge = async () => {
  await new Promise((resolve) => setTimeout(resolve, 800));

  notify("Pull request #140 merged into main");
};

const archive = () => notify("12 notifications archived");

<template>
  <div style="display: flex; gap: 0.5rem; align-items: center;">
    <InlineConfirmButton
      @align="start"
      @variant="primary"
      @confirmVariant="primary"
      @confirmLabel="Merge"
      @pendingLabel="Merging…"
      @successLabel="Merged"
      @onConfirm={{merge}}
    >Merge pull request</InlineConfirmButton>

    <InlineConfirmButton
      @align="start"
      @confirmVariant="primary"
      @confirmLabel="Archive"
      @successLabel="Archived"
      @onConfirm={{archive}}
    >Archive all</InlineConfirmButton>
  </div>

  <Toaster>
    {{#each toasts as |toast|}}
      <Toast @variant="success" @onDismiss={{fn remove toast}}>{{toast.text}}</Toast>
    {{/each}}
  </Toaster>
</template>
```

## Variants

`@variant` colors the first-state button.
`@confirmVariant` colors the confirm button. It is `"danger"` by default.
`@disabled` works as on [Button](/Docs/5-actions/button): the reason shows, and the confirm step does not open.

```gjs live preview no-shadow
import { InlineConfirmButton } from "nvp.ui/inline-confirm-button";

const publish = () => {};

<template>
  <InlineConfirmButton @align="start" @variant="danger" @onConfirm={{publish}}>Delete project</InlineConfirmButton>
  <InlineConfirmButton
    @align="start"
    @variant="primary"
    @confirmVariant="primary"
    @confirmLabel="Publish"
    @onConfirm={{publish}}
  >Publish</InlineConfirmButton>
  <InlineConfirmButton @disabled="There is nothing to clear" @onConfirm={{publish}}>
    Clear all
  </InlineConfirmButton>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Behavior

- The first click shows the confirm step. It does not run `@onConfirm`.
- The confirm step starts with a copy of the button, with the same content. The cancel and confirm buttons slide out from behind it.
- The copy looks pressed, with dimmer text, so it does not look like a third choice.
  A click on it does not run anything: the tab says "please confirm or cancel" for two seconds.
- The cancel button is next to the copy, and the confirm button is the farthest from it.
  A click a little to the side of the first click does not run the action.
- They slide away from the `@align` edge, over the content next to the button. If the nearest clipping ancestor or the viewport has no room on that side, they slide the other way.
- With `prefers-reduced-motion: reduce`, the confirm step shows without the animation.
- The confirm step is in the top layer, so it is on top of everything near it, with an opaque background.
  CSS anchor positioning keeps it on the first-state button. Without anchor positioning, it stays in the page with a high `z-index`.
- A "press esc to cancel" hint shows under the corner of the copy, as under a [Menu](/Docs/5-actions/menu).
  It shows only while a button in the confirm step has a keyboard focus ring, so a mouse click does not show it.
  A "confirm:" tab rises from behind the opposite corner. While `@onConfirm` runs, the tab shows `@pendingLabel`.
  The hint and the tab do not show on touch screens.
- The confirm button runs `@onConfirm`.
- The cancel button, Escape, a press outside the confirm step, or `@timeout` (5 seconds by default) bring back the first state.
  After a press outside, the focus stays where the user pressed.
- The time stops while the focus or the pointer is in the confirm step.
- If `@onConfirm` returns a promise, the confirm step stays, with both buttons disabled, until the promise settles.
- After success, the tab shows `@successLabel` for one second, then the first state comes back.
  The confirm button is disabled during this time. Cancel, Escape or a press outside close the step at once.
- A rejected promise brings back the first state at once. Handle the error in `@onConfirm`.

## Accessibility

- After the first click, the focus moves to the cancel button.
  A second press of Enter or Space, or a quick double click, then does not run the action.
- The confirm and cancel buttons are in a group. The name of the first-state button is the name of the group,
  so screen readers read "Delete file, group, Cancel, button". The copy of the button is `inert` and hidden from screen readers.
- The keyboard focus stays in the confirm step until the user answers. Tab, Shift+Tab and the arrow keys move between the cancel and confirm buttons. All of them wrap.
  This needs [tabster](https://tabster.io). See [Set up](/Docs/1-get-started/intro#set-up).
- A focused button in the confirm step has a 2px focus ring inside it. In light mode, the ring color is mixed toward black on a light button and toward white on a dark one. In dark mode, the ring is the inverse of the button color,
  so the ring meets 3:1 on every `@confirmVariant`.
- After cancel, Escape or the end of `@onConfirm`, the focus goes back to the first-state button.
- After a timeout, the focus stays where the user put it.
- The "confirm:" tab is a polite live region. Screen readers announce `@pendingLabel` while `@onConfirm` runs, and `@successLabel` after it succeeds.
- If `@onConfirm` removes the button (for example the row of a deleted file), move the focus to a related element in your app.

## API Reference

```gjs live no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/inline-confirm-button"
    @name="Signature"
  />
</template>
```

### State Attributes

|         key         | element                                | description                                     |
| :-----------------: | :------------------------------------- | :---------------------------------------------- |
| `[data-confirming]` | `.nvp__inline-confirm-button`          | present while the confirm step shows            |
|  `[data-pending]`   | `.nvp__inline-confirm-button__confirm` | present while `@onConfirm` runs                 |
|   `[data-nudged]`   | `.nvp__inline-confirm-button__confirm` | present after a click on the copy               |
| `[data-succeeded]`  | `.nvp__inline-confirm-button__confirm` | present while the success message shows         |
|    `[data-side]`    | `.nvp__inline-confirm-button__confirm` | `"start"` or `"end"`: the side it lines up with |
|    `[aria-busy]`    | `.nvp__inline-confirm-button__confirm` | `"true"` while `@onConfirm` runs                |

### Styling

| CSS variable                                | default                   |
| :------------------------------------------ | :------------------------ |
| `--inline-confirm-button-background`        | `--color-page-background` |
| `--inline-confirm-button-padding-x`         | `--padding-2`             |
| `--inline-confirm-button-hint-border-color` | `--color-text` at 25%     |
| `--inline-confirm-button-success-color`     | green                     |

| class                                    | description                        |
| :--------------------------------------- | :--------------------------------- |
| `.nvp__inline-confirm-button__confirm`   | the confirm step, a ButtonGroup    |
| `.nvp__inline-confirm-button__echo`      | the copy of the first-state button |
| `.nvp__inline-confirm-button__tab`       | the "confirm:" tab                 |
| `.nvp__inline-confirm-button__kbd-hints` | the "press esc" hint               |
