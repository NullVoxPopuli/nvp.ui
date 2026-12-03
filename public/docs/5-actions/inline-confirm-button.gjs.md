# InlineConfirmButton

A button for a destructive or important action.
The first click does not run the action.
The button stays where it is, and a confirm button and a cancel button slide out from behind it, joined in one [ButtonGroup](/Docs/5-actions/button-group).
Nothing next to the button moves.

```gjs live preview no-shadow
import { InlineConfirmButton } from "nvp.ui";
import { cell } from "ember-resources";

const cleared = cell(0);
const clear = () => cleared.current++;

<template>
  <InlineConfirmButton @confirmLabel="Clear" @onConfirm={{clear}}>Clear all</InlineConfirmButton>

  <p>Cleared {{cleared.current}} times.</p>
</template>
```

## Icon-only button

A button that shows only an icon gets its accessible name from `@label`.
This is the "remove file" button of a file list.
The confirm and cancel buttons slide out from the icon over the file name,
so the other rows do not move.

`@onConfirm` returns a promise here.
Both buttons are disabled, and `@pendingLabel` shows, until the promise settles.

```gjs live preview no-shadow
import { on } from "@ember/modifier";
import { InlineConfirmButton } from "nvp.ui";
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
        <span>{{name}}</span>
        <InlineConfirmButton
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

  <button type="button" {{on "click" reset}}>Reset the demo</button>

  <style>
    .demo-files {
      display: grid;
      gap: 0.25rem;
      max-width: 20rem;
      padding: 0;
      list-style: none;
    }

    .demo-files li {
      display: flex;
      justify-content: space-between;
      align-items: center;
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
import { Button, InlineConfirmButton } from "nvp.ui";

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

## Variants

`@variant` colors the first-state button.
`@confirmVariant` colors the confirm button. It is `"danger"` by default.
`@disabled` works as on [Button](/Docs/5-actions/button): the reason shows, and the confirm step does not open.

```gjs live preview no-shadow
import { InlineConfirmButton } from "nvp.ui";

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
- The confirm step starts with a copy of the button, with the same content. The confirm and cancel buttons slide out from behind it.
- They slide away from the `@align` edge, over the content next to the button. If the nearest clipping ancestor or the viewport has no room on that side, they slide the other way.
- With `prefers-reduced-motion: reduce`, the confirm step shows without the animation.
- The confirm step is in the top layer, so it is on top of everything near it, with an opaque background.
  CSS anchor positioning keeps it on the first-state button. Without anchor positioning, it stays in the page with a high `z-index`.
- A "press esc to cancel" hint shows under the corner of the copy, as under a [Menu](/Docs/5-actions/menu).
  A "confirm:" tab rises from behind the opposite corner. While `@onConfirm` runs, the tab shows `@pendingLabel`.
  The hint and the tab do not show on touch screens.
- The confirm button runs `@onConfirm`.
- The cancel button, Escape, a press outside the confirm step, or `@timeout` (5 seconds by default) bring back the first state.
  After a press outside, the focus stays where the user pressed.
- The time stops while the focus or the pointer is in the confirm step.
- If `@onConfirm` returns a promise, the confirm step stays, with both buttons disabled, until the promise settles.
- A rejected promise also brings back the first state. Handle the error in `@onConfirm`.

## Accessibility

- After the first click, the focus moves to the cancel button.
  A second press of Enter or Space, or a quick double click, then does not run the action.
- The confirm and cancel buttons are in a group. The name of the first-state button is the name of the group,
  so screen readers read "Delete file, group, Cancel, button". The copy of the button is `inert` and hidden from screen readers.
- After cancel, Escape or the end of `@onConfirm`, the focus goes back to the first-state button.
- After a timeout, the focus stays where the user put it.
- The "confirm:" tab is a polite live region. Screen readers announce `@pendingLabel` while `@onConfirm` runs.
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
|    `[data-side]`    | `.nvp__inline-confirm-button__confirm` | `"start"` or `"end"`: the side it lines up with |
|    `[aria-busy]`    | `.nvp__inline-confirm-button__confirm` | `"true"` while `@onConfirm` runs                |

### Styling

| CSS variable                                | default                   |
| :------------------------------------------ | :------------------------ |
| `--inline-confirm-button-background`        | `--color-page-background` |
| `--inline-confirm-button-padding-x`         | `--padding-2`             |
| `--inline-confirm-button-hint-border-color` | `--color-text` at 25%     |

| class                                    | description                        |
| :--------------------------------------- | :--------------------------------- |
| `.nvp__inline-confirm-button__confirm`   | the confirm step, a ButtonGroup    |
| `.nvp__inline-confirm-button__echo`      | the copy of the first-state button |
| `.nvp__inline-confirm-button__tab`       | the "confirm:" tab                 |
| `.nvp__inline-confirm-button__kbd-hints` | the "press esc" hint               |
