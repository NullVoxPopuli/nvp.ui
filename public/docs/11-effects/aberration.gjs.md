# Aberration

`<Aberration>` gives its content colored fringes, like the edges of a photo from a cheap camera lens. Every few seconds, the fringes flicker for a moment.
It's all CSS, without any JavaScript. For something stronger, there's [Glitch](/Docs/11-effects/glitch).

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";

<template>
  <p>The build is <Aberration>definitely</Aberration> fine.</p>
</template>
```

## Sizes

The offsets are in `em`, so they scale with the font size of the content.

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";

<template>
  <h2><Aberration>System error</Aberration></h2>
  <p><small>A <Aberration>small</Aberration> note.</small></p>
</template>
```

## Colors

`--aberration-color` and `--aberration-accent-color` change the colors of the fringes.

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

- The content renders three times, but the two copies are `aria-hidden`, so screen readers only read it once
- The copies are `inert`, so links and buttons in them aren't in the tab order
- The copies are absolutely positioned, so they don't affect the layout
- With `prefers-reduced-motion: reduce`, the copies hold still, as a colored shadow
- Only use this on short text, because long or moving text is hard to read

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
