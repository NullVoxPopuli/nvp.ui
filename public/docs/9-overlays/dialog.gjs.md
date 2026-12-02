# Dialog

A modal dialog with a title bar, a body and an optional footer.
Drag the title bar to move the dialog, for example to see the page behind it.
It is a styled [`Modal` from ember-primitives](https://ember-primitives.pages.dev/3-ui/dialog),
so it is a native `<dialog>` that opens with `showModal()`.

```gjs live preview no-shadow
import { Button, Dialog } from "nvp.ui";

const url = "https://share.glimdown.com/f8b2c1";

const copy = () => navigator.clipboard.writeText(url);

<template>
  <Dialog as |d|>
    <Button {{d.focusOnClose}} @onClick={{d.open}}>Share</Button>

    <d.Dialog @title="Share">
      <:default>
        <p>
          Anyone with this link can see the code in the editor.
        </p>

        <div class="share-field">
          <label for="share-url">Shortened URL</label>
          <span>
            <input id="share-url" value={{url}} readonly />
            <Button @variant="primary" @onClick={{copy}}>Copy</Button>
          </span>
        </div>
      </:default>

      <:footer as |f|>
        <Button @onClick={{f.close}}>Close</Button>
      </:footer>
    </d.Dialog>
  </Dialog>

  <style>
    .share-field {
      display: grid;
      gap: 0.5rem;

      span {
        display: flex;
        gap: 0.5rem;
      }

      input {
        flex: 1;
        min-width: 0;
        padding: 0.25rem 0.5rem;
        border: 1px solid currentColor;
        border-radius: 0.25rem;
        background: transparent;
        color: inherit;
        font: inherit;
      }
    }
  </style>
</template>
```

## A dialog that does not move

Set `@draggable={{false}}` to keep the dialog in the center.

```gjs live preview no-shadow
import { Button, Dialog } from "nvp.ui";

<template>
  <Dialog as |d|>
    <Button {{d.focusOnClose}} @onClick={{d.open}}>Delete file</Button>

    <d.Dialog @title="Delete file?" @draggable={{false}}>
      <:default>
        <p>You cannot undo this.</p>
      </:default>

      <:footer as |f|>
        <Button @onClick={{f.close}}>Cancel</Button>
        <Button @variant="danger" @onClick={{f.close}}>Delete</Button>
      </:footer>
    </d.Dialog>
  </Dialog>
</template>
```

## Long content

The body scrolls when the dialog is too tall for the viewport.
The title bar and the footer stay in view.

```gjs live preview no-shadow
import { Button, Dialog } from "nvp.ui";

const lines = Array.from({ length: 40 }, (_, i) => `Line ${i + 1}`);

<template>
  <Dialog as |d|>
    <Button {{d.focusOnClose}} @onClick={{d.open}}>Show the log</Button>

    <d.Dialog @title="Build log">
      <:default>
        <ol>
          {{#each lines as |line|}}
            <li>{{line}}</li>
          {{/each}}
        </ol>
      </:default>

      <:footer as |f|>
        <Button @onClick={{f.close}}>Close</Button>
      </:footer>
    </d.Dialog>
  </Dialog>
</template>
```

## A form that closes the dialog

A `<form method="dialog">` closes the dialog when it is submitted.
`@onClose` gets the `value` of the button that submitted the form.

```gjs live preview no-shadow
import { Button, Dialog } from "nvp.ui";
import { trackedObject } from "@ember/reactive/collections";

const state = trackedObject({ answer: "none yet" });
const remember = (returnValue) => (state.answer = returnValue || "closed");

<template>
  <Dialog @onClose={{remember}} as |d|>
    <Button {{d.focusOnClose}} @onClick={{d.open}}>Ask</Button>

    <d.Dialog @title="Keep the changes?">
      <form method="dialog" class="answer-form">
        <p>The editor has changes that are not saved.</p>
        <Button type="submit" value="discard">Discard</Button>
        <Button type="submit" value="keep" @variant="primary">Keep</Button>
      </form>
    </d.Dialog>
  </Dialog>

  <p>Answer: {{state.answer}}</p>

  <style>
    .answer-form {
      display: flex;
      flex-wrap: wrap;
      gap: 0.5rem;
      justify-content: end;

      p {
        flex-basis: 100%;
        margin-top: 0;
      }
    }
  </style>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

The dialog follows the [WAI-ARIA dialog (modal) pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/).
The native `<dialog>` and `showModal()` give most of it:

- Focus moves into the dialog when it opens.
  Put `autofocus` on an element to choose which one gets the focus.
- The page behind the dialog is inert. <kbd>Tab</kbd> stays in the dialog.
- <kbd>Escape</kbd> closes the dialog.
- Focus goes back to the button that has `focusOnClose`.

The heading in the title bar is the accessible name of the dialog (`aria-labelledby`).
The close button has the accessible name "Close". Use `@closeLabel` to change it.

Only a pointer can move the dialog.
The move changes only where the dialog is on the screen,
so keyboard and screen reader users do not lose a function.
At phone width, the dialog uses the full width of the screen.

## API Reference

```gjs live no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/dialog" @name="Signature" />
</template>
```

### The yielded `Dialog`

```gjs live no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/dialog"
    @name="DialogContentSignature"
  />
</template>
```

### State Attributes

|        key         | description                                             |
| :----------------: | :------------------------------------------------------ |
| `[data-draggable]` | the dialog can move. Absent with `@draggable={{false}}` |
| `[data-dragging]`  | a pointer drags the dialog now                          |

### CSS Variables

|         variable          | description                                  |
| :-----------------------: | :------------------------------------------- |
|     `--dialog-width`      | the width above phone width. Default `32rem` |
|   `--dialog-background`   | the color of the dialog                      |
|  `--dialog-border-color`  | the border and the divider lines             |
| `--dialog-backdrop-color` | the color over the page behind the dialog    |
