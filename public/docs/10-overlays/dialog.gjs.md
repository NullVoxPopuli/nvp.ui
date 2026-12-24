# Dialog

A modal dialog with a title bar, a body, and an optional footer. You can drag it by the title bar, in case you need to see the page behind it.

It's a styled [`Modal` from ember-primitives](https://ember-primitives.pages.dev/3-ui/dialog), so it's a native `<dialog>` that opens with `showModal()`.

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

When the dialog is too tall for the viewport, the body scrolls, and the title bar and footer stay in view.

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

Submitting a `<form method="dialog">` closes the dialog, and `@onClose` receives the `value` of the button that submitted the form.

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

The dialog follows the [WAI-ARIA dialog (modal) pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/). Most of that comes for free from the native `<dialog>` and `showModal()`:

- The focus moves into the dialog when it opens. To choose which element gets the focus, put `autofocus` on it.
- The page behind the dialog is inert, so <kbd>Tab</kbd> stays in the dialog.
- <kbd>Escape</kbd> closes the dialog.
- When the dialog closes, the focus goes back to the button that has `focusOnClose`.

The heading in the title bar is the accessible name of the dialog (`aria-labelledby`). The close button is named "Close", which you can change with `@closeLabel`.

Dragging the dialog only works with a pointer. All it changes is where the dialog is on the screen, so keyboard and screen-reader users aren't missing out on any functionality. On phones, the dialog uses the full width of the screen.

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

|        key        | description                    |
| :---------------: | :----------------------------- |
| `[data-dragging]` | a pointer drags the dialog now |

### CSS Variables

|         variable          | description                                  |
| :-----------------------: | :------------------------------------------- |
|     `--dialog-width`      | the width above phone width. Default `32rem` |
|   `--dialog-background`   | the color of the dialog                      |
|  `--dialog-border-color`  | the border and the divider lines             |
| `--dialog-backdrop-color` | the color over the page behind the dialog    |
