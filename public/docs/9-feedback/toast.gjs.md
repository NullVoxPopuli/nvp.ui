# Toast

A short message in a corner of the window, such as "Saved", which goes away by itself after `@duration`.

You own the list of toasts. A toast calls `@onDismiss` when it should go away, and it's up to you to remove it.
Don't use toasts for errors, because errors need to stay until the user has read them. That's what [StatusBar](/Docs/9-feedback/status-bar) is for.

Render one `Toaster` for the whole app, for example in the application template, and put each `Toast` in it. The `Toaster` is in the top layer, so the toasts can't be clipped by a parent.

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

For something short, like "URL copied", you don't need a list. Keep one value, and clear it in `@onDismiss`.
`@duration` is in milliseconds, and defaults to 5000.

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

`@onDismiss` receives the reason: `"timeout"` when the time is up, or `"dismiss"` when the user closed the toast.

## Repeated messages

Toasts with the same variant and message are stacked, with a count on the front one. The stack moves to where its newest toast is, and since each toast still has its own time, the stack shrinks as the toasts go away.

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

- The `Toaster` is a region named "Notifications", and its list is a polite live region, so screen readers read each new toast.
- The time is paused while the pointer or the focus is in a toast. Escape, or the dismiss button, closes it.
- Don't use a toast for errors, because errors need to stay until the user has read them. Use a `StatusBar` with `@variant="error"` instead.
- With reduced motion, new toasts don't slide in.
- In a stack, only the front toast can be focused or clicked. The ones behind it are `inert`.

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
