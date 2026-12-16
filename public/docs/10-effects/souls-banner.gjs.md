# Souls Banner

`<SoulsBanner>` shows a large message in a dark band across the window, like the "You died" screen of a soulslike game.
It is a [Banner](/Docs/8-feedback/banner): the band fades in, and the page under it still takes the clicks.
The message grows slowly while it shows. A faint copy of it grows and fades once, as an echo.

You own the time. Set `@isShowing` to `true`, and back to `false` when the message must go away.

```gjs live preview no-shadow
import { SoulsBanner } from "nvp.ui/souls-banner";
import { Button } from "nvp.ui/button";
import { tracked } from "@glimmer/tracking";

const died = tracked(false);
let timer;

const die = () => {
  died.value = true;
  clearTimeout(timer);
  timer = setTimeout(() => (died.value = false), 4000);
};

<template>
  <Button @onClick={{die}}>Jump off the ledge</Button>

  <SoulsBanner @isShowing={{died.value}}>You died</SoulsBanner>
</template>
```

## Messages and colors

Put the message in the block, and set its color with `@color`.
Write the message in normal case. The banner shows it in capital letters, and screen readers read the words, not the letters.

```gjs live preview no-shadow
import { SoulsBanner } from "nvp.ui/souls-banner";
import { Button } from "nvp.ui/button";
import { tracked } from "@glimmer/tracking";

const events = [
  { message: "You died" },
  { message: "Humanity restored", color: "#e6d3a3" },
  { message: "Bonfire lit", color: "#f0a050" },
  { message: "Victory achieved", color: "#e0b84f" },
  { message: "Enemy felled", color: "#e6c15c" },
  { message: "Great enemy felled", color: "#f2d27a" },
];

const current = tracked(events[0]);
const showing = tracked(false);
let timer;

const show = (event) => {
  current.value = event;
  showing.value = true;
  clearTimeout(timer);
  timer = setTimeout(() => (showing.value = false), 4000);
};

<template>
  <div class="events">
    {{#each events as |event|}}
      <Button @onClick={{fn show event}}>{{event.message}}</Button>
    {{/each}}
  </div>

  <SoulsBanner @isShowing={{showing.value}} @color={{current.value.color}}>
    {{current.value.message}}
  </SoulsBanner>

  <style>
    @scope {
      .events {
        display: flex;
        flex-wrap: wrap;
        gap: 0.5rem;
      }
    }
  </style>
</template>
```

## Fonts

The banner uses the first installed font of a serif list: Optimus Princeps, Trajan Pro, Cinzel, Cormorant Garamond, then Georgia.
nvp.ui does not load a font. To use a web font, load it in your app and set `--souls-banner-font-family`.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The banner is a `status` live region, so a screen reader reads the message when it shows.
- The echo is `aria-hidden` and `inert`, so a screen reader reads the message once.
- The band is near black in every theme. The default red has at least 3:1 contrast on the middle of the band, the minimum for large text. Check the contrast of your own `@color`.
- The banner takes no pointer events and no focus. Do not put buttons or links in it.
- With `prefers-reduced-motion: reduce`, the message does not fade, grow, or echo.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/souls-banner"
    @name="SoulsBannerSignature"
  />
</template>
```

### State Attributes

|       key        | description                     |
| :--------------: | :------------------------------ |
| `[data-showing]` | present while the message shows |

### Styling

| CSS variable                   | default                                   |
| :----------------------------- | :---------------------------------------- |
| `--souls-banner-color`         | `#d2232c`, or `@color`                    |
| `--souls-banner-band`          | `rgb(0 0 0 / 0.95)`, the middle of a band |
| `--souls-banner-font-family`   | the serif list in [Fonts](#fonts)         |
| `--souls-banner-font-size`     | `clamp(2rem, 6vw, 4.5rem)`                |
| `--souls-banner-zoom-duration` | `4s`                                      |
| `--souls-banner-echo-duration` | `2.5s`                                    |
| `--banner-fade-duration`       | `1.2s`, `0s` with reduced motion          |
| `--banner-top`                 | `40%`, the middle of the band             |
