# StatusBar

A bar with one message, for information, progress, success, or an error.
Put it wherever the status belongs, like the bottom of a panel, and it shows the message until you change it.

You own the message. The bar shows it, and calls `@onDismiss` when the user dismisses it.
If it's okay for the user to miss the message, like "Saved", use a [Toast](/Docs/9-feedback/toast) instead.

```gjs live preview no-shadow
import { StatusBar } from "nvp.ui/status-bar";

<template>
  <div style="display: grid; gap: 0.5rem;">
    <StatusBar>3 files open</StatusBar>
    <StatusBar @variant="progress">Compiling</StatusBar>
    <StatusBar @variant="success">Compiled in 120 ms</StatusBar>
    <StatusBar @variant="error">Unexpected token on line 4</StatusBar>
  </div>
</template>
```

## Errors and progress in one bar

In this demo, errors stay until they're dismissed, or until the next compile, and progress fades 1 second after the last change.

```gjs live preview no-shadow
import { StatusBar } from "nvp.ui/status-bar";
import { Button } from "nvp.ui/button";
import { tracked } from "@glimmer/tracking";

const error = tracked(undefined);
const progress = tracked("Ready");
let step = 0;

const compile = () => {
  error.value = undefined;
  step += 1;
  progress.value = `Compiled ${step} time(s)`;
};
const fail = () => (error.value = "Unexpected token on line 4");
const dismiss = () => (error.value = undefined);

<template>
  <div style="display: flex; gap: 0.5rem; margin-bottom: 0.5rem;">
    <Button @onClick={{compile}}>Compile</Button>
    <Button @variant="danger" @onClick={{fail}}>Fail</Button>
  </div>

  <div
    style="position: relative; height: 8rem; border: 1px solid; border-radius: 0.25rem; overflow: hidden;"
  >
    <StatusBar
      style="position: absolute; inset: auto 0 0 0;"
      @variant={{if error.value "error" "info"}}
      @fadeAfter={{1000}}
      @onDismiss={{if error.value dismiss}}
      @dismissLabel="Dismiss the error"
    >
      {{if error.value error.value progress.value}}
    </StatusBar>
  </div>
</template>
```

Keep the bar on the page, and only change its content. Screen readers read changes in a bar that's already on the page, but may miss a bar that's added at the same time as its message.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- A `StatusBar` has two live regions, which both stay on the page. Errors go in the `role="alert"` region, which screen readers read immediately. All other messages go in the `role="status"` region, which screen readers read when the user is idle.
- A faded `StatusBar` is still on the page, so the next message goes in the same live region.
- With reduced motion, the bar disappears without fading, and the progress spinner stops.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/status-bar" @name="Signature" />
</template>
```

### State Attributes

|       key        | description                           |
| :--------------: | :------------------------------------ |
| `[data-variant]` | the variant of the bar                |
|  `[data-faded]`  | present on the bar after `@fadeAfter` |

### Styling

| CSS variable                 | default                        |
| :--------------------------- | :----------------------------- |
| `--status-bar-color`         | `--color-primary`, per variant |
| `--status-bar-background`    | `--status-bar-color` at 12%    |
| `--status-bar-padding-y`     | `--padding-1`                  |
| `--status-bar-padding-x`     | `--padding-3`                  |
| `--status-bar-fade-duration` | `0.25s`                        |
