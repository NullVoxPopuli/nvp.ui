# InlineConfirmButton

A button for destructive or important actions, where the first click only asks if you're sure.

The button stays where it is, while a cancel button and a confirm button slide out from behind it, joined in one [ButtonGroup](/Docs/6-actions/button-group). The confirm button is the one farthest from where you clicked, and nothing around the button moves.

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

For an icon-only button, `@label` is the accessible name.
Here, each file is a chip with a remove button right after its name. The cancel and confirm buttons slide out over the name, so the other chips don't move.

In this demo, `@onConfirm` returns a promise, so until the promise settles, both buttons are disabled and `@pendingLabel` is shown. There's no success message, because the chip is gone at that point.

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

The button keeps its place during the confirm step, and the buttons next to it don't move.
With `@align="start"`, the confirm and cancel buttons slide out over the buttons after it, or the other way if there isn't enough room.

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

When `@onConfirm` succeeds, the tab shows `@successLabel` ("Done" by default) with a check mark for one second, and then the button goes back to how it was.
If the user _must_ see the result, show a [Toast](/Docs/9-feedback/toast) as well.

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

`@variant` is the color of the initial button, and `@confirmVariant` is the color of the confirm button, which is `"danger"` by default.
`@disabled` works the same as it does on [Button](/Docs/6-actions/button): the reason is shown, and the confirm step doesn't open.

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

Opening the confirm step:

- The first click shows the confirm step, and doesn't run `@onConfirm`.
- The confirm step starts with a copy of the button, and the cancel and confirm buttons slide out from behind it.
- The copy looks pressed, with dimmer text, so that it doesn't look like a third choice. Clicking it doesn't run anything, and the tab says "please confirm or cancel" for two seconds.
- The cancel button is next to the copy, and the confirm button is the farthest away, so clicking a little to the side of the first click doesn't run the action either.
- The buttons slide away from the `@align` edge, over the content next to the button. If the nearest clipping ancestor or the viewport doesn't have room on that side, they slide the other way.
- With `prefers-reduced-motion: reduce`, there's no animation.
- The confirm step has an opaque background, and is in the top layer, so it's on top of everything near it. CSS anchor positioning keeps it on the button, and in browsers without anchor positioning, it stays in the page with a high `z-index`.

Hints:

- A "press esc to cancel" hint shows under the corner of the copy, like it does under a [Menu](/Docs/6-actions/menu). It's only there while a button in the confirm step has a keyboard focus ring, so you won't see it when using a mouse.
- A "confirm:" tab rises from behind the opposite corner, and shows `@pendingLabel` while `@onConfirm` runs.
- Neither of these show on touch screens.

Leaving the confirm step:

- The confirm button runs `@onConfirm`. If that returns a promise, the confirm step stays, with both buttons disabled, until the promise settles.
- After success, the tab shows `@successLabel` for one second, and then the initial button comes back. The confirm button is disabled during this time, but cancel, Escape, or a press outside will close the step immediately.
- If the promise rejects, the initial button comes back immediately. Handle the error in `@onConfirm`.
- The cancel button, Escape, a press outside, or `@timeout` (5 seconds by default) also bring back the initial button. After a press outside, the focus stays where the user pressed.
- The timeout is paused while the focus or the pointer is in the confirm step.

## Accessibility

- After the first click, the focus moves to the cancel button, so that pressing Enter or Space again, or double clicking, doesn't run the action.
- The confirm and cancel buttons are in a group, which has the same name as the initial button, so screen readers read "Delete file, group, Cancel, button". The copy of the button is `inert` and hidden from screen readers.
- The keyboard focus stays in the confirm step until the user answers. Tab, Shift+Tab, and the arrow keys all move between the cancel and confirm buttons, and wrap. This needs [tabster](https://tabster.io). See [Set up](/Docs/1-get-started/intro#set-up).
- The focused button in the confirm step has a 2px focus ring inside of it. The ring has the hue of `--ring-hue`, and is dark on light buttons and light on dark ones, so it meets 3:1 on every `@confirmVariant`.
- After cancel, Escape, or the end of `@onConfirm`, the focus goes back to the initial button.
- After a timeout, the focus stays where the user put it.
- The "confirm:" tab is a polite live region, so screen readers announce `@pendingLabel` while `@onConfirm` runs, and `@successLabel` after it succeeds.
- If `@onConfirm` removes the button (for example, when it's in the row of a deleted file), it's up to your app to move the focus to something related.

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
