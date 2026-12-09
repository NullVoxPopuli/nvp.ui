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

|          name          | description                                                    |
| :--------------------: | :------------------------------------------------------------- |
|    `--space-color`     | The color of the gas and the outer disk. Default: #7451ac      |
| `--space-accent-color` | The color of the glow and the hot inner disk. Default: #f08c5a |
