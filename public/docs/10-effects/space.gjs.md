# Space

`<Space>` draws an animated space scene behind some content.
A WebGL shader draws each frame on the GPU.
Use it for a hero section, an empty state, or a 404 page.

```gjs live preview no-shadow
import { Space } from "nvp.ui/space";

<template>
  <Space class="hero">
    <h2>To infinity</h2>
    <p>The stars come closer while you read.</p>
  </Space>

  <style>
    @scope {
      .hero {
        display: grid;
        place-content: center;
        min-height: 16rem;
        text-align: center;
      }
    }
  </style>
</template>
```

## Scenes

Set `@scene` to pick a shader.

```gjs live preview no-shadow
import { Space } from "nvp.ui/space";

<template>
  <div class="scenes">
    <Space @scene="starfield" class="scene">starfield</Space>
    <Space @scene="nebula" class="scene">nebula</Space>
    <Space @scene="warp" class="scene">warp</Space>
    <Space @scene="black-hole" class="scene">black-hole</Space>
  </div>

  <style>
    @scope {
      .scenes {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(14rem, 1fr));
        gap: 1rem;
      }

      .scene {
        min-height: 10rem;
        padding: 0.5rem 0.75rem;
        border-radius: 0.5rem;
        font-family: monospace;
      }
    }
  </style>
</template>
```

## Tilt

For `black-hole`, `@tilt` sets the angle of the view above the disk, in degrees.
The shader bends each ray of light around the hole.
So the far side of the disk shows above and below the shadow, and the stars behind it bend into arcs.

```gjs live preview no-shadow
import { tracked } from "@glimmer/tracking";
import { Space } from "nvp.ui/space";

<template>
  <label class="tilt">
    Tilt:
    {{tilt.value}}°
    <input type="range" min="-90" max="90" value={{tilt.value}} {{on "input" setTilt}} />
  </label>

  <Space @scene="black-hole" @tilt={{tilt.value}} class="hole" />

  <style>
    @scope {
      .tilt {
        display: flex;
        gap: 1rem;
        align-items: center;
        margin-block-end: 0.5rem;
      }

      .hole {
        min-height: 20rem;
        border-radius: 0.5rem;
      }
    }
  </style>
</template>

const tilt = tracked(10);

function setTilt(event) {
  tilt.value = Number(event.target.value);
}
```

## Speed

`@speed` multiplies the speed of the animation.

```gjs live preview no-shadow
import { Space } from "nvp.ui/space";

<template>
  <Space @scene="warp" @speed={{3}} class="fast">
    <h2>Light speed</h2>
  </Space>

  <style>
    @scope {
      .fast {
        display: grid;
        place-content: center;
        min-height: 12rem;
      }
    }
  </style>
</template>
```

## Colors

Set `--space-color` and `--space-accent-color` to change the colors of the gas, the streaks, and the glow.
The `black-hole` disk takes its colors from the temperature of the gas, so only `--space-color` shows there, as a faint tint in the sky.
The shader reads them once, when it renders.

```gjs live preview no-shadow
import { Space } from "nvp.ui/space";

<template>
  <Space @scene="nebula" class="green">
    <h2>Somewhere else</h2>
  </Space>

  <style>
    @scope {
      .green {
        --space-color: #1f8a5b;
        --space-accent-color: #3aa0ff;

        display: grid;
        place-content: center;
        min-height: 12rem;
      }
    }
  </style>
</template>
```

## Accessibility

- The canvas is `aria-hidden`, so a screen reader reads only the content
- The content color is light, because the scene is dark in both themes
- With `prefers-reduced-motion: reduce`, the shader draws one still frame
- The shader stops when the scene scrolls off screen
- Without WebGL, a dark CSS gradient shows instead

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/space" @name="SpaceSignature" />
</template>
```

### CSS Variables

|          name          | description                                                 |
| :--------------------: | :---------------------------------------------------------- |
|    `--space-color`     | The color of the main gas and the streaks. Default: #7451ac |
| `--space-accent-color` | The color of the bright gas and the glow. Default: #f08c5a  |
