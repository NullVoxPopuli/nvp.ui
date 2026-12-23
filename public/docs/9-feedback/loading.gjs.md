# Loading

`<Loading>` shows that something is loading.
A WebGL shader draws a ring of glowing plasma, with a bright head that goes around it.
With `@progress`, the ring fills to a value instead.

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template><Loading /></template>
```

## Label

A screen reader reads `@label` when the indicator shows. The default is "Loading".
The label is not visible, so put visible text next to it if the wait is long.

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template>
  <p class="saving">
    <Loading @label="Saving your changes" />
    Saving...
  </p>

  <style>
    @scope {
      .saving {
        display: flex;
        align-items: center;
        gap: 0.5rem;
      }
    }
  </style>
</template>
```

## Size

Set `--loading-size` to change the size. The default is `2.5rem`.

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template>
  <div class="sizes">
    <Loading class="small" />
    <Loading />
    <Loading class="large" />
  </div>

  <style>
    @scope {
      .sizes {
        display: flex;
        align-items: center;
        gap: 1rem;
      }

      .small {
        --loading-size: 1.5rem;
      }

      .large {
        --loading-size: 6rem;
      }
    }
  </style>
</template>
```

## Progress

Set `@progress` to a number from 0 to 100 when you know how far along the work is.
The ring stops spinning, and an arc fills clockwise from the top to the value.
A new value moves the arc over a few frames, so it does not jump.

```gjs live preview no-shadow
import { tracked } from "@glimmer/tracking";
import { Loading } from "nvp.ui/loading";

<template>
  <label class="upload">
    <Loading @progress={{progress.value}} @label="Upload" class="ring" />
    <input type="range" min="0" max="100" value={{progress.value}} {{on "input" update}} />
    {{progress.value}}%
  </label>

  <style>
    @scope {
      .upload {
        display: flex;
        align-items: center;
        gap: 1rem;
      }

      .ring {
        --loading-size: 4rem;
      }
    }
  </style>
</template>

const progress = tracked(40);

function update(event) {
  progress.value = Number(event.target.value);
}
```

## Speed

`@speed` multiplies the speed of the animation.

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template>
  <Loading @speed={{0.5}} />
  <Loading @speed={{2}} />
</template>
```

## Colors

Set `--loading-color` and `--loading-accent-color` to change the colors.
The head has the first color, and the tail fades to the second.
The shader reads them once, when it renders, so use plain colors, not `light-dark()`.

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template>
  <Loading class="warm" />

  <style>
    @scope {
      .warm {
        --loading-color: #f43f5e;
        --loading-accent-color: #f59e0b;
      }
    }
  </style>
</template>
```

## Accessibility

- The element has `role="status"`, so a screen reader reads the label when it shows
- With `@progress`, the element is a `role="progressbar"`, with `@label` as its name and the value in `aria-valuenow`
- The canvas is `aria-hidden`
- With `prefers-reduced-motion: reduce`, the shader draws one still frame
- The shader stops when the indicator scrolls off screen
- Without WebGL, a CSS ring shows instead

Each indicator uses one WebGL context.
Browsers limit the number of contexts on a page, and drop the oldest when there are too many.
A dropped indicator shows the CSS ring, so use one indicator for a group, not one for each row.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/loading/component"
    @name="LoadingSignature"
  />
</template>
```

### CSS Variables

|           name           | description                                         |
| :----------------------: | :-------------------------------------------------- |
|     `--loading-size`     | The width and height. Default: 2.5rem               |
|    `--loading-color`     | The color of the head of the ring. Default: #8b5cf6 |
| `--loading-accent-color` | The color at the end of the tail. Default: #22d3ee  |
