# Loading

`<Loading>` shows that something is loading, with a ring of glowing plasma (drawn by a WebGL shader), and a bright head that goes around it.
With `@progress`, the ring fills up to a value instead.

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template><Loading /></template>
```

## Label

Screen readers read `@label` when the indicator shows, which is "Loading" by default. The label isn't visible, so if the wait is long, put some visible text next to it.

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

`--loading-size` changes the size. The default is `2.5rem`.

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

If you know how far along the work is, set `@progress` to a number from 0 to 100. The ring stops spinning, and an arc fills clockwise from the top.
When the value changes, the arc moves over a few frames, rather than jumping.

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

`--loading-color` is the color of the head, and `--loading-accent-color` is the color that the tail fades to.
The shader only reads these once, when it renders, so they need to be plain colors, and not `light-dark()`.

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

- The element has `role="status"`, so screen readers read the label when it shows
- With `@progress`, the element is a `role="progressbar"`, where `@label` is the name, and the value is in `aria-valuenow`
- The canvas is `aria-hidden`
- With `prefers-reduced-motion: reduce`, the shader draws one still frame
- The shader stops when the indicator scrolls off screen
- Without WebGL, there's a CSS ring instead

Each indicator uses one WebGL context, and browsers limit how many of those a page can have, dropping the oldest when there are too many. A dropped indicator falls back to the CSS ring, so use one indicator for a group, rather than one for each row.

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
