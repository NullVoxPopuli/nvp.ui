# Glitch

`<Glitch>` splits some content into colored, shifted slices, like a bad video signal.
Most of the time the content is calm. A short burst of slices plays every few seconds.

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <p>The build is <Glitch>definitely</Glitch> fine.</p>
</template>
```

## Sizes

The offsets use `em` units, so they grow with the font size of the content.

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <h2><Glitch>System error</Glitch></h2>
  <p><small>A <Glitch>small</Glitch> note.</small></p>
</template>
```

## Colors

Set `--glitch-color` and `--glitch-accent-color` to change the colors of the slices.

```gjs live preview no-shadow
import { Glitch } from "nvp.ui/glitch";

<template>
  <p>
    <Glitch class="retro">Green and amber</Glitch>
    slices.
  </p>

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
- The copies are absolutely positioned, so the layout does not change
- With `prefers-reduced-motion: reduce`, the copies hold still as a colored shadow
- Use it on short text. Long or moving text is hard to read

## API Reference

```gjs live no-shadow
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
|    `--glitch-color`     | The color of the left copy. #0a8fa8 light, #3fd8f5 dark  |
| `--glitch-accent-color` | The color of the right copy. #c2255c light, #ff5c93 dark |
