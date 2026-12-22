# Souls Banner

A [Banner](/Docs/9-feedback/banner) in the style of the "You died" screen of a soulslike game.

You control when it is visible, with `@isShowing`. `@color` sets the text color, and `@echo` adds a faint copy that grows and fades.
Write the message in normal case. CSS makes it uppercase, so that screen readers do not spell it out.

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

The banner uses the first of these fonts that is installed: Optimus Princeps, Trajan Pro, Cinzel, Cormorant Garamond, Georgia.
To use a web font, load it in your app, and set `--souls-banner-font-family`.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The banner is a `role="status"` live region. Screen readers read the message once, also with `@echo`.
- The band is near black in every theme. The default red has a contrast of about 3.7:1, above the 3:1 minimum for large text. Check the contrast of your own `@color`.
- It does not take focus or pointer events. Do not put buttons or links in it.
- With `prefers-reduced-motion: reduce`, the message does not animate.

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

|       key        | description                         |
| :--------------: | :---------------------------------- |
| `[data-showing]` | present while the banner is visible |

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
