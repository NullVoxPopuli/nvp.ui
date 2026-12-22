# InlineConfirmButton

A button that asks for confirmation before it runs a destructive or important action.
The first click slides out a cancel button and a confirm button. Nothing else on the page moves.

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

`@label` is the accessible name of an icon-only button.

In this demo, `@onConfirm` returns a promise. Both buttons are disabled, and `@pendingLabel` is visible, until it settles.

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

`@align="start"` makes the cancel and confirm buttons slide toward the end of the row. If there is no room, they slide the other way.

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

When `@onConfirm` succeeds, `@successLabel` ("Done" by default) appears for one second. Then the button resets.
For a result that the user must not miss, show a [Toast](/Docs/9-feedback/toast) too.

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

`@variant` colors the button, and `@confirmVariant` colors the confirm button (`"danger"` by default).
`@disabled` takes a reason, as on [Button](/Docs/6-actions/button).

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

- These cancel: the cancel button, Escape, a press outside, or `@timeout` (5 seconds by default). The timeout pauses while the confirm step has focus or the pointer is over it.
- The confirm button is the farthest from the first click, to prevent accidental confirms.
- The original button stays visible but inactive. A click on it shows "please confirm or cancel".
- The confirm step renders in the top layer, so nothing covers or clips it.
- If `@onConfirm` returns a promise, the confirm step stays open until it settles.
- If the promise rejects, the button resets. Handle the error in `@onConfirm`.

## Accessibility

- The first click moves focus to the cancel button, so a double click or a second Enter does not confirm.
- Cancel and confirm are in a group with the name of the original button. Screen readers announce, for example, "Delete file, group, Cancel, button".
- Tab and the arrow keys stay in the confirm step. This needs [tabster](/Docs/1-get-started/intro#set-up).
- After cancel, Escape, or the end of `@onConfirm`, focus returns to the original button. After a timeout or a press outside, focus does not move.
- Screen readers announce `@pendingLabel` and `@successLabel`.
- With `prefers-reduced-motion: reduce`, the buttons do not slide.
- If `@onConfirm` removes the button, move focus to a related element.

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

|         key         | element                                | description                                           |
| :-----------------: | :------------------------------------- | :---------------------------------------------------- |
| `[data-confirming]` | `.nvp__inline-confirm-button`          | present during the confirm step                       |
|  `[data-pending]`   | `.nvp__inline-confirm-button__confirm` | present while `@onConfirm` runs                       |
|   `[data-nudged]`   | `.nvp__inline-confirm-button__confirm` | present after a click on the inactive original button |
| `[data-succeeded]`  | `.nvp__inline-confirm-button__confirm` | present while `@successLabel` is visible              |
|    `[data-side]`    | `.nvp__inline-confirm-button__confirm` | `"start"` or `"end"`: the edge it aligns to           |
|    `[aria-busy]`    | `.nvp__inline-confirm-button__confirm` | `"true"` while `@onConfirm` runs                      |

### Styling

| CSS variable                                | default                   |
| :------------------------------------------ | :------------------------ |
| `--inline-confirm-button-background`        | `--color-page-background` |
| `--inline-confirm-button-padding-x`         | `--padding-2`             |
| `--inline-confirm-button-hint-border-color` | `--color-text` at 25%     |
| `--inline-confirm-button-success-color`     | green                     |

| class                                    | description                              |
| :--------------------------------------- | :--------------------------------------- |
| `.nvp__inline-confirm-button__confirm`   | the confirm step, a ButtonGroup          |
| `.nvp__inline-confirm-button__echo`      | the inactive copy of the original button |
| `.nvp__inline-confirm-button__tab`       | the "confirm:" label                     |
| `.nvp__inline-confirm-button__kbd-hints` | the "press esc" hint                     |
