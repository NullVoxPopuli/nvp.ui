# Toast

A short message in a corner of the window, for example "Saved".
It goes away by itself after `@duration`.

You own the list of toasts. A toast calls `@onDismiss` when it must go away, and you remove it.
For an error, use a [StatusBar](/Docs/9-feedback/status-bar): an error must stay until the user reads it.

Render one `Toaster` for the app, for example in the application template.
Put each `Toast` in it.
The `Toaster` is in the top layer, so no parent clips the toasts.

```gjs live preview no-shadow
import { Toast, Toaster } from "nvp.ui/toast";
import { Button } from "nvp.ui/button";
import { trackedArray } from "@ember/reactive/collections";

const toasts = trackedArray();
let count = 0;

const save = () => toasts.push({ id: ++count, text: `Saved draft ${count}` });
const remove = (toast) => toasts.splice(toasts.indexOf(toast), 1);

<template>
  <Button @onClick={{save}}>Save</Button>

  <Toaster>
    {{#each toasts as |toast|}}
      <Toast @variant="success" @onDismiss={{fn remove toast}}>{{toast.text}}</Toast>
    {{/each}}
  </Toaster>
</template>
```

## One message at a time

For a short message such as "URL copied", keep one value, and clear it in `@onDismiss`.
`@duration` sets the time in milliseconds. The default is 5000.

```gjs live preview no-shadow
import { Toast, Toaster } from "nvp.ui/toast";
import { Button } from "nvp.ui/button";
import { tracked } from "@glimmer/tracking";

const copied = tracked(false);
const copy = () => (copied.value = true);
const hide = () => (copied.value = false);

<template>
  <Button @onClick={{copy}}>Copy the URL</Button>

  <Toaster @position="top-end">
    {{#if copied.value}}
      <Toast @duration={{2000}} @onDismiss={{hide}}>URL copied to the clipboard</Toast>
    {{/if}}
  </Toaster>
</template>
```

`@onDismiss` gets the reason: `"timeout"` when the time is over, and `"dismiss"` when the user closed the toast.

## Repeated messages

Toasts with the same variant and message show as one stack, with a count on the toast in front.
The stack moves to the place of its newest toast.
Each toast keeps its own time, so the stack gets smaller as the toasts go away.

```gjs live preview no-shadow
import { Toast, Toaster } from "nvp.ui/toast";
import { Button } from "nvp.ui/button";
import { trackedArray } from "@ember/reactive/collections";

const toasts = trackedArray();
let count = 0;

const add = (text, variant) => toasts.push({ id: ++count, text, variant });
const remove = (toast) => toasts.splice(toasts.indexOf(toast), 1);

<template>
  <Button @onClick={{fn add "Copied to the clipboard" "info"}}>Copy</Button>
  <Button @onClick={{fn add "Saved" "success"}}>Save</Button>

  <Toaster>
    {{#each toasts as |toast|}}
      <Toast @variant={{toast.variant}} @onDismiss={{fn remove toast}}>{{toast.text}}</Toast>
    {{/each}}
  </Toaster>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The `Toaster` is a region named "Notifications". Its list is a polite live region, so a screen reader reads each new toast.
- A toast stops its time while the pointer is on it, or while the focus is in it. Escape, or the dismiss button, closes it.
- A toast is not for errors: an error must stay until the user reads it. Use a `StatusBar` with `@variant="error"`.
- With reduced motion, a new toast does not slide in.
- In a stack, only the toast in front takes the focus and the pointer. The toasts behind it are `inert`.

## API Reference

### Toaster

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/toast"
    @name="ToasterSignature"
  />
</template>
```

### Toast

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/toast" @name="ToastSignature" />
</template>
```

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs @package="." @module="declarations/components/toast" @name="DismissReason" />
</template>
```

### State Attributes

|         key          | description                                                                       |
| :------------------: | :-------------------------------------------------------------------------------- |
|  `[data-position]`   | the corner of the `.nvp__toaster`                                                 |
|   `[data-variant]`   | the variant of a `.nvp__toast`                                                    |
|    `[data-timed]`    | present on a toast that goes away by itself, so not with `@duration={{Infinity}}` |
|   `[data-stacked]`   | present on a toast behind the front toast of a stack                              |
| `[data-stack-count]` | the number of toasts in the stack, on the front toast                             |

### Styling

| CSS variable             | default                                                 |
| :----------------------- | :------------------------------------------------------ |
| `--toaster-offset`       | `--padding-4`                                           |
| `--toaster-width`        | `22rem`                                                 |
| `--toaster-gap`          | `--gap-2`                                               |
| `--toaster-stack-offset` | `0.375rem`, the edge of each toast behind the front one |
| `--toast-color`          | `--color-primary`, per variant. The color of the icon   |
| `--toast-border-color`   | 15% of `--color-text`                                   |
| `--toast-background`     | `--reason-background-color`                             |
| `--toast-padding`        | `--padding-3`                                           |
