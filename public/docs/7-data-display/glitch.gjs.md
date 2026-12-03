# Glitch

`<Glitch>` tears some content into skewed, colored slices, like a broken video signal.
The effect is only CSS. It runs no JavaScript.
The content is calm for about a second, then it tears. On hover or focus, it glitches without a pause.
For a quieter effect, use [Aberration](/Docs/7-data-display/aberration).

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h2><Glitch>SYSTEM FAILURE</Glitch></h2>
  <p>The build is <Glitch>definitely</Glitch> fine.</p>
</template>
```

## Sizes

The offsets use `em` units, so they grow with the font size of the content.

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h1><Glitch>404</Glitch></h1>
  <p><small>A <Glitch>small</Glitch> note.</small></p>
</template>
```

## Colors

Set `--glitch-color` and `--glitch-accent-color` to change the colors of the slices.

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h2><Glitch class="retro">GAME OVER</Glitch></h2>

  <style>
    @scope {
      .retro {
        --glitch-color: #2f9e44;
        --glitch-accent-color: #e8890c;
      }
    }
  </style>
</template>
```

## Accessibility

- The content renders three times. The two copies are `aria-hidden`, so a screen reader reads the content once
- The copies are `inert`, so links and buttons in them are not in the tab order
- The copies are absolutely positioned and only transforms move, so the layout does not change
- No rule changes opacity, so nothing flashes
- With `prefers-reduced-motion: reduce`, the copies hold still as a colored shadow
- The content does not wrap. Use it on a few words. Long or moving text is hard to read

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/glitch"
    @name="GlitchSignature"
  />
</template>
```

### CSS Variables

|          name           | description                                              |
| :---------------------: | :------------------------------------------------------- |
|    `--glitch-color`     | The color of the left copy. #00b3d6 light, #00f0ff dark  |
| `--glitch-accent-color` | The color of the right copy. #e0115f light, #ff2a7a dark |
