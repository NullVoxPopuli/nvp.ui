# Spinner

A ring that turns while work runs, for example while a page loads data.
Without `@progress`, a short arc goes around the ring.
With `@progress`, the arc grows to show how far along the work is.

```gjs live preview no-shadow
import { Spinner } from "nvp.ui/spinner";

<template><Spinner /></template>
```

## Size

`@size` is `"small"`, `"medium"` or `"large"`.

```gjs live preview no-shadow
import { Spinner } from "nvp.ui/spinner";

<template>
  <div style="display: flex; align-items: center; gap: 1rem;">
    <Spinner @size="small" />
    <Spinner @size="medium" />
    <Spinner @size="large" />
  </div>
</template>
```

## Speed

`@speed` is `"slow"`, `"normal"` or `"fast"`.

```gjs live preview no-shadow
import { Spinner } from "nvp.ui/spinner";

<template>
  <div style="display: flex; align-items: center; gap: 1rem;">
    <Spinner @speed="slow" />
    <Spinner @speed="normal" />
    <Spinner @speed="fast" />
  </div>
</template>
```

## Progress

Set `@progress` from 0 to 100 when you know how far along the work is.

```gjs live preview no-shadow
import { Spinner } from "nvp.ui/spinner";
import { tracked } from "@glimmer/tracking";

<template>
  <div style="display: flex; align-items: center; gap: 1rem;">
    <Spinner @size="large" @progress={{progress.value}} aria-label="Upload" />
    <label>
      Progress
      <input type="range" min="0" max="100" value={{progress.value}} {{on "input" setProgress}} />
    </label>
    <span>{{progress.value}}%</span>
  </div>
</template>

const progress = tracked(40);

function setProgress(event) {
  progress.value = Number(event.target.value);
}
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The spinner is a `progressbar`. Its default name is "Loading". Give it a better name with `aria-label`.
- With `@progress`, the spinner sets `aria-valuenow`, so a screen reader reads the percent.
- Without `@progress`, the spinner has no value, and a screen reader announces it as busy.
- With reduced motion, the ring turns 4 times slower and the arc does not animate when it grows.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/spinner" @name="Signature" />
</template>
```

### State Attributes

|          key           | description                         |
| :--------------------: | :---------------------------------- |
|     `[data-size]`      | `"small"`, `"medium"` or `"large"`  |
|     `[data-speed]`     | `"slow"`, `"normal"` or `"fast"`    |
| `[data-indeterminate]` | present when `@progress` is not set |

### Styling

| CSS variable            | default                                |
| :---------------------- | :------------------------------------- |
| `--spinner-size`        | `1rem`, `2rem` or `3rem`, per size     |
| `--spinner-duration`    | `1.6s`, `0.8s` or `0.4s`, per speed    |
| `--spinner-thickness`   | `3`, in units of the 24-unit `viewBox` |
| `--spinner-color`       | `--color-primary`                      |
| `--spinner-track-color` | `--color-text` at 15%                  |
