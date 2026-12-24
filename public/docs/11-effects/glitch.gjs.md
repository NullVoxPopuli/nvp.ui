# Glitch

`<Glitch>` tears its content into skewed, colored slices, like a broken video signal. It's calm for about a second, and then it tears. On hover or focus, it glitches without a pause.
It's all CSS, without any JavaScript. For something quieter, there's [Aberration](/Docs/11-effects/aberration).

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h2><Glitch>SYSTEM FAILURE</Glitch></h2>
  <p>The build is <Glitch>definitely</Glitch> fine.</p>
</template>
```

## Sizes

The offsets are in `em`, so they scale with the font size of the content.

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h1><Glitch>404</Glitch></h1>
  <p><small>A <Glitch>small</Glitch> note.</small></p>
</template>
```

## Colors

`--glitch-color` and `--glitch-accent-color` change the colors of the slices.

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

- The content renders three times, but the two copies are `aria-hidden`, so screen readers only read it once
- The copies are `inert`, so links and buttons in them aren't in the tab order
- The copies are absolutely positioned, and only their transforms change, so they don't affect the layout
- Opacity never changes, so nothing flashes
- With `prefers-reduced-motion: reduce`, the copies hold still, as a colored shadow
- The content doesn't wrap, so only use this on a few words. Long or moving text is hard to read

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
