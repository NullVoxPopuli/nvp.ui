# Sparkles

`<Sparkles>` puts twinkling stars around its content.
The star and the twinkle are from the replay-repeat welcome art, and the colors are from the purple Kerrigan avatar on [nullvoxpopuli.com](https://nullvoxpopuli.com).

```gjs live preview no-shadow
import { Sparkles } from "nvp.ui/sparkles";

<template>
  <p>The <Sparkles>new</Sparkles> editor is here.</p>
</template>
```

## Sizes

The stars are in `em`, so they scale with the font size of the content.

```gjs live preview no-shadow
import { Sparkles } from "nvp.ui/sparkles";

<template>
  <h2><Sparkles>You did it</Sparkles></h2>
  <p><small>A <Sparkles>small</Sparkles> note.</small></p>
</template>
```

## Colors

`--sparkles-color` and `--sparkles-accent-color` change the colors of the stars.

```gjs live preview no-shadow
import { Sparkles } from "nvp.ui/sparkles";

<template>
  <p>
    <Sparkles class="gold">Gold</Sparkles>
    and
    <Sparkles class="teal">teal</Sparkles>
    stars.
  </p>

  <style>
    @scope {
      .gold {
        --sparkles-color: #c48a00;
        --sparkles-accent-color: #e0b84d;
      }
      .teal {
        --sparkles-color: #0f7c7c;
        --sparkles-accent-color: #4fb3b3;
      }
    }
  </style>
</template>
```

## Accessibility

- The stars are `aria-hidden`, so screen readers only read the content
- The stars are absolutely positioned, so they don't affect the layout
- With `prefers-reduced-motion: reduce`, the stars hold still

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/sparkles"
    @name="SparklesSignature"
  />
</template>
```

### CSS Variables

|           name            | description                                                  |
| :-----------------------: | :----------------------------------------------------------- |
|    `--sparkles-color`     | The color of the large stars. #7451ac light, #b08dff dark    |
| `--sparkles-accent-color` | The color of the small top star. #814f62 light, #d0a39c dark |
