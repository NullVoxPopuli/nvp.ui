# Dialog

A modal dialog with a title bar, a body, and an optional footer. Drag the title bar to move it.
It is a styled [`Modal` from ember-primitives](https://ember-primitives.pages.dev/3-ui/dialog), which uses a native `<dialog>`.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Dialog } from "nvp.ui/dialog";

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

## Long content

The body scrolls when the dialog is taller than the viewport. The title bar and the footer stay visible.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Dialog } from "nvp.ui/dialog";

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

A `<form method="dialog">` closes the dialog on submit. `@onClose` receives the `value` of the submit button.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Dialog } from "nvp.ui/dialog";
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

- Focus moves into the dialog when it opens, to the `autofocus` element if there is one.
- The page behind the dialog is inert.
- <kbd>Escape</kbd> closes the dialog.
- Focus returns to the button that has `focusOnClose`.
- The title names the dialog. `@closeLabel` names the close button. Default: "Close".

At phone width, the dialog fills the width of the screen.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/dialog" @name="Signature" />
</template>
```

### The yielded `Dialog`

```gjs live preview no-shadow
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

|        key        | description                         |
| :---------------: | :---------------------------------- |
| `[data-dragging]` | present while the dialog is dragged |

### CSS Variables

|         variable          | description                                        |
| :-----------------------: | :------------------------------------------------- |
|     `--dialog-width`      | the width, except at phone width. Default: `32rem` |
|   `--dialog-background`   | the background                                     |
|  `--dialog-border-color`  | the color of the border and the dividers           |
| `--dialog-backdrop-color` | the color over the page behind the dialog          |
