# Sparkles

Adds twinkling stars around its content.

The star comes from the replay-repeat welcome art, and the colors from the purple Kerrigan avatar on [nullvoxpopuli.com](https://nullvoxpopuli.com).

```gjs live preview no-shadow
import { Sparkles } from "nvp.ui/sparkles";

<template>
  <p>The <Sparkles>new</Sparkles> editor is here.</p>
</template>
```

## Sizes

The stars scale with the font size.

```gjs live preview no-shadow
import { Sparkles } from "nvp.ui/sparkles";

<template>
  <h2><Sparkles>You did it</Sparkles></h2>
  <p><small>A <Sparkles>small</Sparkles> note.</small></p>
</template>
```

## Colors

Set `--sparkles-color` and `--sparkles-accent-color`:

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

- The stars are hidden from screen readers.
- With `prefers-reduced-motion: reduce`, the stars do not move.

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

|           name            | description                                                              |
| :-----------------------: | :----------------------------------------------------------------------- |
|    `--sparkles-color`     | the color of the large stars. `#7451ac` in light mode, `#b08dff` in dark |
| `--sparkles-accent-color` | the color of the small star. `#814f62` in light mode, `#d0a39c` in dark  |
