# Animation speed

`--duration-scale` multiplies the duration and the delay of every transition and animation in nvp.ui.
The default is `1`. `2` is twice as slow, `0.5` is twice as fast, and `0` turns the motion off.
Like every other variable, it can be set on the whole page or on one part of it.

Pick a speed, then hover, click, and confirm the buttons below.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ButtonGroup } from "nvp.ui/button-group";
import { InlineConfirmButton } from "nvp.ui/inline-confirm-button";
import { Sparkles } from "nvp.ui/sparkles";
import { ToggleButton } from "nvp.ui/toggle-button";
import { htmlSafe } from "@ember/template";
import { tracked } from "@glimmer/tracking";

<template>
  <ButtonGroup aria-label="Speed">
    {{#each SCALES as |scale|}}
      <ToggleButton @pressed={{eq scale current.value}} @onClick={{fn choose scale}}>
        {{scale}}×
      </ToggleButton>
    {{/each}}
  </ButtonGroup>

  <div class="speed-demo" style={{styleFor current.value}}>
    <Button>Hover me</Button>
    <InlineConfirmButton @confirmLabel="Yes, really" @onConfirm={{noop}}>
      Confirm
    </InlineConfirmButton>
    <p>The <Sparkles>stars</Sparkles> twinkle at the same speed.</p>
  </div>

  <style>
    @scope {
      .speed-demo {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        gap: var(--gap-4);
        margin-block-start: var(--gap-4);
      }
    }
  </style>
</template>

const SCALES = [0, 0.5, 1, 2, 4];
const current = tracked(1);

function choose(scale) {
  current.value = scale;
}

function styleFor(scale) {
  return htmlSafe(`--duration-scale: ${scale}`);
}

function noop() {}
```

Loading indicators, such as the [Spinner](/Docs/9-feedback/spinner), keep their own speed.
A spinner that stops looks frozen.
The time that a [Toast](/Docs/9-feedback/toast) stays on screen does not change either, because it is reading time.

## Setting the speed

For the whole app:

```css
:root {
  --duration-scale: 0.5;
}
```

For one part of the page:

```css
.slow-motion {
  --duration-scale: 3;
}
```

## Reduced motion

With `prefers-reduced-motion`, nvp.ui sets `--fade-duration` to `0s`, so fades are instant.
Other motion keeps its speed. To turn all motion off, set the scale to `0`:

```css
@media (prefers-reduced-motion: reduce) {
  :root {
    --duration-scale: 0;
  }
}
```

## In your own CSS

Multiply your own durations by the scale, so they follow the same setting.

```gjs live preview no-shadow
import { ToggleButton } from "nvp.ui/toggle-button";
import { htmlSafe } from "@ember/template";
import { tracked } from "@glimmer/tracking";

<template>
  <ToggleButton @pressed={{moved.value}} @onClick={{toggle}}>Move</ToggleButton>

  {{#each SCALES as |scale|}}
    <div class="track" style={{styleFor scale}}>
      <span class="label">{{scale}}×</span>
      <span class="dot" data-moved={{moved.value}}></span>
    </div>
  {{/each}}

  <style>
    @scope {
      .track {
        display: flex;
        align-items: center;
        gap: var(--gap-2);
        margin-block-start: var(--gap-2);
      }
      .label {
        inline-size: 3rem;
        font-variant-numeric: tabular-nums;
      }
      .dot {
        inline-size: 1rem;
        block-size: 1rem;
        border-radius: 50%;
        background: var(--color-primary);
        transition: translate calc(0.5s * var(--duration-scale)) cubic-bezier(0.65, 0, 0.35, 1);
      }
      .dot[data-moved] {
        translate: 8rem 0;
      }
    }
  </style>
</template>

const SCALES = [0, 0.5, 1, 2, 4];
const moved = tracked(false);

function toggle() {
  moved.value = !moved.value;
}

function styleFor(scale) {
  return htmlSafe(`--duration-scale: ${scale}`);
}
```
