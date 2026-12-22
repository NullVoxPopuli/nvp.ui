# Aberration

Adds colored fringes to its content, like the chromatic aberration of a camera lens. They flicker every few seconds.
It is CSS only. For a stronger effect, use [Glitch](/Docs/11-effects/glitch).

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";

<template>
  <p>The build is <Aberration>definitely</Aberration> fine.</p>
</template>
```

## Sizes

The offsets scale with the font size.

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";

<template>
  <h2><Aberration>System error</Aberration></h2>
  <p><small>A <Aberration>small</Aberration> note.</small></p>
</template>
```

## Colors

Set `--aberration-color` and `--aberration-accent-color`:

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";

<template>
  <p>
    <Aberration class="retro">Green and amber</Aberration>
    fringes.
  </p>

  <style>
    @scope {
      .retro {
        --aberration-color: #2f9e44;
        --aberration-accent-color: #e8890c;
      }
    }
  </style>
</template>
```

## Accessibility

- The content renders three times, but screen readers and the tab order get it once.
- With `prefers-reduced-motion: reduce`, the fringes do not flicker.
- Use it on short text. Long or moving text is hard to read.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/aberration"
    @name="AberrationSignature"
  />
</template>
```

### CSS Variables

|            name             | description                                                             |
| :-------------------------: | :---------------------------------------------------------------------- |
|    `--aberration-color`     | the color of the left copy. `#0a8fa8` in light mode, `#3fd8f5` in dark  |
| `--aberration-accent-color` | the color of the right copy. `#c2255c` in light mode, `#ff5c93` in dark |
