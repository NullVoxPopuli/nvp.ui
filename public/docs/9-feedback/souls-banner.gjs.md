# Souls Banner

`<SoulsBanner>` shows a large message in a dark band across the window, like the "You died" screen of a soulslike game.
It's a [Banner](/Docs/9-feedback/banner), so the band fades in, and the page under it can still be clicked. The message then comes into focus, and slowly grows while it's showing.

You control the timing, by setting `@isShowing` to `true`, and then back to `false` when the message should go away.

The message goes in the block, and `@color` sets its color. Write the message in normal case, because the banner already displays it in capital letters, and this way screen readers read words instead of letters.
`@echo` adds a faint copy of the message that grows and fades once.

```gjs live preview no-shadow
import { SoulsBanner } from "nvp.ui/souls-banner";
import { Button } from "nvp.ui/button";
import { tracked } from "@glimmer/tracking";

const events = [
  { message: "You died" },
  { message: "Humanity restored", color: "#e6d3a3" },
  { message: "Bonfire lit", color: "#f0a050" },
  { message: "Victory achieved", color: "#e0b84f" },
  { message: "Enemy felled", color: "#e6c15c", echo: true },
  { message: "Great enemy felled", color: "#f2d27a", echo: true },
];

const current = tracked(events[0]);
const showing = tracked(false);
let timer;

const show = (event) => {
  current.value = event;
  showing.value = true;
  clearTimeout(timer);
  timer = setTimeout(() => (showing.value = false), 3000);
};

<template>
  <div class="events">
    {{#each events as |event|}}
      <Button @onClick={{fn show event}}>{{event.message}}</Button>
    {{/each}}
  </div>

  <SoulsBanner
    @isShowing={{showing.value}}
    @color={{current.value.color}}
    @echo={{current.value.echo}}
  >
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

The banner uses the first installed font from this list: Optimus Princeps, Trajan Pro, Cinzel, Cormorant Garamond, and then Georgia.
nvp.ui doesn't load any fonts, so if you want a web font, load it in your app and set `--souls-banner-font-family`.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The banner is a `status` live region, so screen readers read the message when it shows.
- The echo is `aria-hidden` and `inert`, so the message is only read once.
- The band is near black in every theme. The default red has about 3.7:1 contrast on the middle of the band, which is above the 3:1 minimum for large text (the red in the games is darker, at about 2:1). If you set your own `@color`, check its contrast.
- The banner doesn't receive pointer events or focus, so don't put buttons or links in it.
- With `prefers-reduced-motion: reduce`, the message doesn't fade, grow, or echo.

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
| `--souls-banner-font-size`     | `clamp(2rem, 7vw, 6rem)`                  |
| `--souls-banner-text-delay`    | `0.25s`, the message after the band       |
| `--souls-banner-zoom-duration` | `3s`                                      |
| `--souls-banner-echo-duration` | `2.5s`, with `@echo`                      |
| `--banner-fade-duration`       | `0.5s`, `0s` with reduced motion          |
| `--banner-top`                 | `40%`, the middle of the band             |
