# Loading

An animated ring, drawn with WebGL, that shows that something is loading. With `@progress`, it shows how much is done.
For a CSS-only alternative, use a [Spinner](/Docs/9-feedback/spinner).

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template><Loading /></template>
```

## Label

`@label` is the accessible name. The default is "Loading". It is not visible, so for a long wait, add visible text too.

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

`--loading-size` sets the size. The default is `2.5rem`.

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

Set `@progress` to a number from 0 to 100. The ring stops spinning, and fills clockwise from the top.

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

`@speed` multiplies the animation speed.

```gjs live preview no-shadow
import { Loading } from "nvp.ui/loading";

<template>
  <Loading @speed={{0.5}} />
  <Loading @speed={{2}} />
</template>
```

## Colors

`--loading-color` is the color of the head, and `--loading-accent-color` is the color of the tail.
They are read once, on render, and cannot use `light-dark()`.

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

- Without `@progress`, the element has `role="status"`. With it, the element has `role="progressbar"`.
- With `prefers-reduced-motion: reduce`, the ring does not move.

## Performance

Each `<Loading>` uses a WebGL context, and browsers limit how many a page can have. Use one for a group of items, not one for each row.
Without a context, a CSS ring renders instead. The animation stops while the ring is off screen.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/loading"
    @name="LoadingSignature"
  />
</template>
```

### CSS Variables

|           name           | description                               |
| :----------------------: | :---------------------------------------- |
|     `--loading-size`     | the width and height. Default: `2.5rem`   |
|    `--loading-color`     | the color of the head. Default: `#8b5cf6` |
| `--loading-accent-color` | the color of the tail. Default: `#22d3ee` |
