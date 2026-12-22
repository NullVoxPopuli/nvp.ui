# Space

An animated space scene behind its content, drawn with WebGL, for example for a hero section or a 404 page.
To draw your own scene, see [Making shaders](/Docs/11-effects/shaders).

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

`@scene` picks the scene.

```gjs live preview no-shadow
import { Space } from "nvp.ui/space";

<template>
  <div class="scenes">
    <Space @scene="starfield" class="scene">starfield</Space>
    <Space @scene="nebula" class="scene">nebula</Space>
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

`@speed` multiplies the animation speed.

```gjs live preview no-shadow
import { Space } from "nvp.ui/space";

<template>
  <Space @speed={{4}} class="fast">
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

Set `--space-color` and `--space-accent-color`. They are read once, on render.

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

- The canvas is hidden from screen readers.
- The scene is dark in both themes, so the content is always light.
- With `prefers-reduced-motion: reduce`, the scene does not move.
- Without WebGL, a dark CSS gradient renders instead.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/space" @name="SpaceSignature" />
</template>
```

### CSS Variables

|          name          | description                                                |
| :--------------------: | :--------------------------------------------------------- |
|    `--space-color`     | the main color of the gas and the glow. Default: `#7451ac` |
| `--space-accent-color` | the color of the bright gas. Default: `#f08c5a`            |
