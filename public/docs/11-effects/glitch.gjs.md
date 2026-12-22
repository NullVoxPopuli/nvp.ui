# Glitch

Tears its content into colored slices, like a broken video signal. It glitches every few seconds, and continuously on hover or focus.
It is CSS only. For a subtler effect, use [Aberration](/Docs/11-effects/aberration).

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h2><Glitch>SYSTEM FAILURE</Glitch></h2>
  <p>The build is <Glitch>definitely</Glitch> fine.</p>
</template>
```

## Sizes

The offsets scale with the font size.

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h1><Glitch>404</Glitch></h1>
  <p><small>A <Glitch>small</Glitch> note.</small></p>
</template>
```

## Colors

Set `--glitch-color` and `--glitch-accent-color`:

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

- The content renders three times, but screen readers and the tab order get it once.
- With `prefers-reduced-motion: reduce`, the slices do not move.
- The content does not wrap. Use it on a few words.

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

|          name           | description                                                             |
| :---------------------: | :---------------------------------------------------------------------- |
|    `--glitch-color`     | the color of the left copy. `#00b3d6` in light mode, `#00f0ff` in dark  |
| `--glitch-accent-color` | the color of the right copy. `#e0115f` in light mode, `#ff2a7a` in dark |
