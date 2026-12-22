# RangeSlider

A slider with two thumbs, for a range such as prices or a time window.
It is a styled [`Slider` from ember-primitives](https://ember-primitives.pages.dev/3-ui/slider).

```gjs live preview no-shadow
import { RangeSlider } from "nvp.ui/range-slider";
import { trackedObject } from "@ember/reactive/collections";

const loop = trackedObject({ start: 12, end: 18 });
const update = (start, end) => {
  loop.start = start;
  loop.end = end;
};

const seconds = (value) => `${value.toFixed(1)}s`;

<template>
  <RangeSlider
    @label="Loop"
    @max={{60}}
    @step={{0.5}}
    @start={{loop.start}}
    @end={{loop.end}}
    @onChange={{update}}
    @formatValue={{seconds}}
  />

  <p>The loop plays from {{seconds loop.start}} to {{seconds loop.end}}.</p>
</template>
```

## Content on the track

The default block renders in the track, under the thumbs. Use the yielded `position` to convert a value to a percentage of the track width, for example to place a playhead.

```gjs live preview no-shadow
import { RangeSlider } from "nvp.ui/range-slider";
import { trackedObject } from "@ember/reactive/collections";
import { htmlSafe } from "@ember/template";

const loop = trackedObject({ start: 20, end: 70 });
const update = (start, end) => {
  loop.start = start;
  loop.end = end;
};

const at = (percent) => htmlSafe(`left: ${percent}%`);

<template>
  <RangeSlider
    @label="Loop"
    @max={{100}}
    @start={{loop.start}}
    @end={{loop.end}}
    @onChange={{update}}
    as |track|
  >
    <span class="playhead" style={{at (track.position 45)}}></span>
  </RangeSlider>

  <style>
    .playhead {
      position: absolute;
      inset-block: 0;
      width: 2px;
      background: currentColor;
      pointer-events: none;
    }
  </style>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

The slider follows the [WAI-ARIA multi-thumb slider pattern](https://www.w3.org/WAI/ARIA/apg/patterns/slider-multithumb/).
Each thumb is an `<input type="range">`, in a `group` named by `@label`.

| key                       | action                       |
| :------------------------ | :--------------------------- |
| `ArrowLeft` / `ArrowDown` | one step lower               |
| `ArrowRight` / `ArrowUp`  | one step higher              |
| `PageDown` / `PageUp`     | a larger step lower / higher |
| `Home`                    | to the lowest allowed value  |
| `End`                     | to the highest allowed value |

The thumbs cannot cross, and stay at least `@minGap` apart.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/range-slider"
    @name="Signature"
  />
</template>
```

### State Attributes

|                key                 | description               |
| :--------------------------------: | :------------------------ |
|      `[data-part]` on a thumb      | `start` or `end`          |
| `[data-active]` on a thumb's input | the thumb that moved last |

### Styling

| CSS variable                        | default                  |
| :---------------------------------- | :----------------------- |
| `--range-slider-track-height`       | `0.5rem`                 |
| `--range-slider-thumb-width`        | `0.75rem`                |
| `--range-slider-thumb-height`       | `1.75rem`                |
| `--range-slider-track-color`        | `--color-text` at 15%    |
| `--range-slider-range-color`        | `--color-primary` at 60% |
| `--range-slider-thumb-color`        | `--color-primary`        |
| `--range-slider-thumb-border-color` | `--color-text` at 60%    |
