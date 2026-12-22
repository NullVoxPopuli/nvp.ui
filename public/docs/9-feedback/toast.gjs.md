# Toast

A short message in a corner of the window, for example "Saved". It closes after `@duration`.
For an error, use a [StatusBar](/Docs/9-feedback/status-bar), which stays until the user reads it.

Render one `Toaster` for the app, for example in the application template, and put each `Toast` in it.
You own the list of toasts. Remove a toast in its `@onDismiss`.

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

To show one toast at a time, keep a single value, and clear it in `@onDismiss`.
`@duration` is in milliseconds. The default is 5000.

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

`@onDismiss` receives the reason: `"timeout"`, or `"dismiss"` when the user closes the toast.

## Repeated messages

Toasts with the same variant and message stack, with a count on the front one. Each toast keeps its own duration.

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

- The `Toaster` is a region named "Notifications", with a polite live region that announces each toast.
- The duration pauses while a toast has focus or the pointer is over it. Escape closes the toast.
- In a stack, only the front toast takes focus. The others are `inert`.
- With reduced motion, toasts do not slide in.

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

|         key          | description                                                                    |
| :------------------: | :----------------------------------------------------------------------------- |
|  `[data-position]`   | on the `.nvp__toaster`: its corner                                             |
|   `[data-variant]`   | on a `.nvp__toast`: its variant                                                |
|    `[data-timed]`    | present on a toast that closes by itself, so not with `@duration={{Infinity}}` |
|   `[data-stacked]`   | present on a toast behind the front one                                        |
| `[data-stack-count]` | on the front toast: the number of toasts in the stack                          |

### Styling

| CSS variable             | default                                                 |
| :----------------------- | :------------------------------------------------------ |
| `--toaster-offset`       | `--padding-4`                                           |
| `--toaster-width`        | `22rem`                                                 |
| `--toaster-gap`          | `--gap-2`                                               |
| `--toaster-stack-offset` | `0.375rem`, the edge of each toast behind the front one |
| `--toast-color`          | `--color-primary`, per variant                          |
| `--toast-background`     | `--reason-background-color`                             |
| `--toast-padding`        | `--padding-2` `--padding-3`                             |
