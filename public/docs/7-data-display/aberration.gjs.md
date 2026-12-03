# Aberration

`<Aberration>` gives some content colored fringes, like the color edges of a cheap camera lens.
The effect is only CSS. It runs no JavaScript.
Every few seconds, the fringes flicker for a moment. For a stronger effect, use [Glitch](/Docs/7-data-display/glitch).

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";

<template>
  <p>The build is <Aberration>definitely</Aberration> fine.</p>
</template>
```

## Sizes

The offsets use `em` units, so they grow with the font size of the content.

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";

<template>
  <h2><Aberration>System error</Aberration></h2>
  <p><small>A <Aberration>small</Aberration> note.</small></p>
</template>
```

## Colors

Set `--aberration-color` and `--aberration-accent-color` to change the colors of the fringes.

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

- The content renders three times. The two copies are `aria-hidden`, so a screen reader reads the content once
- The copies are `inert`, so links and buttons in them are not in the tab order
- The copies are absolutely positioned, so the layout does not change
- With `prefers-reduced-motion: reduce`, the copies hold still as a colored shadow
- Use it on short text. Long or moving text is hard to read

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

|            name             | description                                              |
| :-------------------------: | :------------------------------------------------------- |
|    `--aberration-color`     | The color of the left copy. #0a8fa8 light, #3fd8f5 dark  |
| `--aberration-accent-color` | The color of the right copy. #c2255c light, #ff5c93 dark |
