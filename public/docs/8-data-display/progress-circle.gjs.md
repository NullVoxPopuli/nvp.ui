# Progress Circle

`<ProgressCircle>` shows progress as a ring that fills up, with the percent in the middle. `@value` goes from 0 to 100.

```gjs live preview
import { ProgressCircle } from "nvp.ui/progress-circle";
import { tracked } from "@glimmer/tracking";
import { resource } from "ember-resources";

const randomValue = resource(({ on }) => {
  let value = tracked(randomPercent());
  let interval = setInterval(() => (value.value = randomPercent()), 3000);
  on.cleanup(() => clearInterval(interval));

  return () => value.value;
});

const randomPercent = () => Math.random() * 100;

<template>
  <div style="display: flex; gap: 1.5rem">
    <ProgressCircle @color="#FF1E7D" @value={{(randomValue)}} aria-label="demo-pink" />

    <ProgressCircle @color="#1EFF7D" @value={{(randomValue)}} aria-label="demo-green" />
  </div>
</template>
```

## Fixed values

When `@value` changes, the ring moves to the new value in half a second.

```gjs live preview no-shadow
import { ProgressCircle } from "nvp.ui/progress-circle";

<template>
  <div style="display: flex; gap: 1.5rem">
    <ProgressCircle @color="var(--color-primary)" @value={{25}} aria-label="Upload" />
    <ProgressCircle @color="var(--color-danger)" @value={{100}} aria-label="Build" />
  </div>
</template>
```

## Accessibility

The component uses the [ember-primitives Progress](https://ember-primitives.pages.dev/3-ui/progress).

- The root element has `role="progressbar"`, with `aria-valuemin`, `aria-valuemax`, and `aria-valuenow`
- `aria-valuetext` reads the value as a percent, for example "25%"
- Give each circle a name with `aria-label` or `aria-labelledby`

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/progress-circle"
    @name="Signature"
  />
</template>
```

### Classes & Attributes

| Selector               |                                                              |
| ---------------------- | ------------------------------------------------------------ |
| `.nvp_progress-circle` | the root element                                             |
| `[data-percent]`       | on the root: the value as a percent, rounded to two decimals |
| `[data-state]`         | on the root: `loading`, or `complete` at 100                 |
