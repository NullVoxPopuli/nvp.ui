# StatusBar

Shows one message: information, progress, success, or an error. Put it near what it describes, for example at the bottom of a panel.

You own the message. It stays until you change it, and `@onDismiss` is called when the user dismisses it.
For a message that the user can miss, such as "Saved", use a [Toast](/Docs/9-feedback/toast).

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

Here, an error stays until the user dismisses it or compiles again. Progress fades 1 second after the last change.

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

Keep the bar rendered, and change its content. Screen readers can miss a message that renders together with its bar.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- Errors go in a `role="alert"` region, which screen readers announce immediately. Other messages go in a `role="status"` region, which waits until the user is idle.
- With reduced motion, the bar hides without a fade, and the progress icon does not spin.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/status-bar" @name="Signature" />
</template>
```

### State Attributes

|       key        | description                |
| :--------------: | :------------------------- |
| `[data-variant]` | the variant                |
|  `[data-faded]`  | present after `@fadeAfter` |

### Styling

| CSS variable                 | default                        |
| :--------------------------- | :----------------------------- |
| `--status-bar-color`         | `--color-primary`, per variant |
| `--status-bar-background`    | `--status-bar-color` at 12%    |
| `--status-bar-padding-y`     | `--padding-1`                  |
| `--status-bar-padding-x`     | `--padding-3`                  |
| `--status-bar-fade-duration` | `0.25s`                        |
