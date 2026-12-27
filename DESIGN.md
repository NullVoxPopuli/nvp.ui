---
version: 1
name: nvp-ui-design
description: A professional, sleek interface system for Ember apps. Gently rounded corners, hairline low-contrast borders, high-contrast system typography, and restrained fade-only motion. Depth comes from surface color-mixing and drop shadows, never gradients, blur, or decoration. Light and dark are equal first-class themes, driven by color-scheme with per-subtree overrides. Every token below is a CSS custom property from src/components/variables.css (colors.primary is --color-primary, rounded.radius is --radius, and so on); when this file and that CSS disagree, the CSS wins.

colors:
  page-background: "#eeeeee"
  text: "#121212"
  primary: "#88cdff"
  secondary: "#aaaaff"
  danger: "#ff66bb"
  border: "#efefef"
  button: "rgb(220, 220, 220)"
  header-background: "#ffffff"
  disable-mix: "#bbbbbb"
  ring: "rgb(100, 100, 224)"
  ring-inner: "#ffffff"

colors-dark:
  page-background: "#111111"
  text: "#ffffff"
  primary: "#00cdff"
  secondary: "#5555ff"
  danger: "#ee0055"
  border: "#222222"
  button: "rgb(100, 100, 100)"
  header-background: "#111111"
  disable-mix: "#000000"
  ring: "rgb(224, 78, 57)"
  ring-inner: "#000000"

typography:
  body:
    fontFamily: "ui-sans-serif, sans-serif"
    lineHeight: 1.5rem

rounded:
  radius: 0.25rem

spacing:
  gap-1: 0.25rem
  gap-2: 0.5rem
  gap-3: 0.75rem
  gap-4: 1rem
  padding-1: 0.25rem
  padding-2: 0.5rem
  padding-3: 0.75rem
  padding-4: 1rem

borders:
  width: 1px
  style: solid

shadows:
  sm: "drop-shadow(0px 2px 0.125rem rgba(0, 0, 0, 0.15))"
  md: "drop-shadow(0px 2px 0.25rem rgba(0, 0, 0, 0.2))"
  lg: "drop-shadow(0px 2px 0.5rem rgba(0, 0, 0, 0.25))"
  xl: "drop-shadow(0px 2px 0.75rem rgba(0, 0, 0, 0.3))"
  xl2: "drop-shadow(0px 2px 1rem rgba(0, 0, 0, 0.3))"

z-index:
  hover: 10
  focused: 11
  site-nav: 50

motion:
  fade-duration: 0.125s
  duration-scale: 1

components:
  button:
    import: "nvp.ui/button"
    backgroundColor: "{colors.button}"
    textColor: "{colors.text}"
    rounded: "{rounded.radius}"
    padding: "{spacing.padding-1} {spacing.padding-3}"
    variants: "primary | secondary | danger, by swapping backgroundColor for {colors.primary} / {colors.secondary} / {colors.danger}"
    states: "hover/pressed/disabled are color-mix() derivations; disabled via [aria-disabled] with a reason tooltip"
    cssApi: "--button-*"
  toggle-button:
    import: "nvp.ui/toggle-button"
    extends: "{components.button}"
    states: "[aria-pressed='true'] renders held-down (mixes toward black)"
  menu:
    import: "nvp.ui/menu"
    trigger: "{components.button}"
    surface: "nested .surface with {shadows.md}"
    cssApi: "--menu-border-color"
  tabs:
    import: "nvp.ui/tabs"
    tab: "{components.button}"
    panel: "1px {colors.border} border; the selected tab fuses with the panel edge"
    cssApi: "--tab-*, --tabpanel-*"
  header:
    import: "nvp.ui/header"
    backgroundColor: "{colors.header-background}"
    zIndex: "{z-index.site-nav}"
    position: "auto | top | bottom (container-aware)"
  application-shell:
    import: "nvp.ui/application-shell"
    regions: "header, navigation, main; built-in mobile menu"
  card:
    pattern: "a composition, not a component (there is no Card in the kit, on purpose)"
    surface: ".surface, plus .elevation-sm when it should float"
    border: "{borders.width} {borders.style} {colors.border}"
    rounded: "{rounded.radius}"
    padding: "calc(1.25 * {spacing.padding-4})"
    bodyText: "color-mix(in oklab, {colors.text} 80%, transparent)"
    grid: "repeat(auto-fit, minmax(min(100%, 20rem), 1fr)) with {spacing.gap-4} gutters"
  navigation:
    import: "nvp.ui/navigation"
    cssApi: "--navigation-*"
  navigation-list:
    import: "nvp.ui/navigation-list"
    current: "accent-derived background from {colors.primary}"
    cssApi: "--navigation-list-*"
  polite-sticky:
    import: "nvp.ui/polite-sticky"
    behavior: "sticky chrome that slides away while scrolling into content"
  avatar:
    import: "nvp.ui/avatar"
    rounded: "{rounded.radius}"
    cssApi: "--avatar-*"
  timeline:
    import: "nvp.ui/timeline"
    dot: "status colors derive from {colors.primary}"
    cssApi: "--timeline-*"
  browser-window:
    import: "nvp.ui/browser-window"
    cssApi: "--browser-window-*"
  callout:
    import: "nvp.ui/callout"
    variants: "tip | important | warning | danger, by swapping --callout-color; the background and title are color-mix() derivations"
    cssApi: "--callout-*"
  progress-circle:
    import: "nvp.ui/progress-circle"
    stroke: "{colors.primary}"
  external-link:
    import: "nvp.ui/external-link"
    behavior: "external-indicator icon, safe rel defaults"
  theme:
    import: "nvp.ui/theme"
    behavior: "scopes a subtree to light or dark; sets color-scheme"
  theme-toggle:
    import: "nvp.ui/theme-toggle"
    behavior: "user-facing switch, synchronized with color-scheme"
---

# Design

The design reference for `nvp.ui`, for both people and AI agents building apps with it, following the [DESIGN.md](https://getdesign.md) convention.

Every value in this document comes from [`src/components/variables.css`](https://github.com/NullVoxPopuli/nvp.ui/blob/main/src/components/variables.css). If this document and that CSS disagree, the CSS wins.

> The code fences below are live demos using the real components and tokens, which you can see by [viewing this document on the docs site](https://ui.nullvoxpopuli.com/Docs/1-get-started/design).
> On GitHub, you'll only see the source.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";

<template>
  <div class="hero">
    <p class="kicker">nvp.ui</p>
    <p class="display">Professional and sleek ember apps, quickly.</p>
    <p class="sub">
      Surfaces for depth, thin borders, the platform's own font, and support for both light and
      dark.
    </p>
    <p class="actions">
      <Button @variant="primary">Get started</Button>
      <Button>Browse components</Button>
    </p>
  </div>

  <style>
    @scope {
      .hero {
        background: var(--gradient-hero);
        border-radius: var(--radius);
        color: white;
        display: grid;
        gap: var(--gap-3);
        justify-items: start;
        padding: calc(3 * var(--padding-4)) calc(2 * var(--padding-4));
      }
      p {
        margin: 0;
      }
      .kicker {
        font-size: 0.875rem;
        font-weight: 700;
        letter-spacing: 0.1em;
        opacity: 0.85;
        text-transform: uppercase;
      }
      .display {
        font-size: 2.5rem;
        font-weight: 700;
        line-height: 1.1;
      }
      .sub {
        max-width: 34rem;
        opacity: 0.9;
      }
      .actions {
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-2);
        margin-top: var(--gap-2);
      }
    }
  </style>
</template>
```

## Overview

The goal is to look professional and sleek, and to otherwise stay out of the way of your app's content. Corners are gently rounded, borders are thin and low-contrast, text is high-contrast in the system's own font, and the only motion is fading.

Depth comes from mixing surface colors and from drop shadows, rather than from gradients, blur, or decoration.

In general:

- The page background is near-neutral in both themes, with cool, saturated accents (cyan / periwinkle / pink).
- Structure comes from _surfaces_, where nesting automatically lightens panels, so borders can stay thin.
- One radius token shapes the entire kit, and one font token sets all the type, so re-theming is a handful of `:root` declarations.
- States (hover, pressed, disabled) are `color-mix()`ed from the base tokens, rather than being new colors.
- Light and dark are equally supported. The theme comes from `color-scheme`, and can be overridden at any DOM level.
- Accessibility features are part of the design. The two-layer focus ring, `prefers-reduced-motion` support, and disabled-reason tooltips are all styled on purpose, and shouldn't be removed.

## Colors

The tokens are named by what they're for, rather than by which color they are:

| Token                     | Light                                                                  | Dark                                                                  | Use                                                                            |
| ------------------------- | ---------------------------------------------------------------------- | --------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| `--color-page-background` | ![light page background](https://placehold.co/48x24/eeeeee/eeeeee.png) | ![dark page background](https://placehold.co/48x24/111111/111111.png) | The page; surfaces are derived from this                                       |
| `--color-text`            | ![light text](https://placehold.co/48x24/121212/121212.png)            | ![dark text](https://placehold.co/48x24/ffffff/ffffff.png)            | Body text, near-max contrast against the page                                  |
| `--color-primary`         | ![light primary](https://placehold.co/48x24/88cdff/88cdff.png)         | ![dark primary](https://placehold.co/48x24/00cdff/00cdff.png)         | Primary actions, accents, `accent-color`                                       |
| `--color-secondary`       | ![light secondary](https://placehold.co/48x24/aaaaff/aaaaff.png)       | ![dark secondary](https://placehold.co/48x24/5555ff/5555ff.png)       | Secondary actions                                                              |
| `--color-danger`          | ![light danger](https://placehold.co/48x24/ff66bb/ff66bb.png)          | ![dark danger](https://placehold.co/48x24/ee0055/ee0055.png)          | Destructive actions                                                            |
| `--border-color`          | ![light border](https://placehold.co/48x24/efefef/efefef.png)          | ![dark border](https://placehold.co/48x24/222222/222222.png)          | Thin borders, close to the page background, because surfaces do the separating |

The accents are cool and saturated, against a near-neutral page background. Don't add new hues, use `color-mix()` with these tokens instead.

The swatches follow the active theme, so try flipping the site's theme toggle:

```gjs live preview no-shadow
<template>
  <div class="palette">
    <div class="swatch">
      <div class="field" style="background: var(--color-page-background)"></div>
      <p class="token">--color-page-background</p>
      <p class="use">The page; surfaces are derived from it</p>
    </div>
    <div class="swatch">
      <div class="field" style="background: var(--color-text)"></div>
      <p class="token">--color-text</p>
      <p class="use">Body text, near-max contrast</p>
    </div>
    <div class="swatch">
      <div class="field" style="background: var(--color-primary)"></div>
      <p class="token">--color-primary</p>
      <p class="use">Primary actions, accents, accent-color</p>
    </div>
    <div class="swatch">
      <div class="field" style="background: var(--color-secondary)"></div>
      <p class="token">--color-secondary</p>
      <p class="use">Secondary actions</p>
    </div>
    <div class="swatch">
      <div class="field" style="background: var(--color-danger)"></div>
      <p class="token">--color-danger</p>
      <p class="use">Destructive actions</p>
    </div>
    <div class="swatch">
      <div class="field" style="background: var(--border-color)"></div>
      <p class="token">--border-color</p>
      <p class="use">Thin borders</p>
    </div>
  </div>

  <style>
    @scope {
      .palette {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(min(100%, 12rem), 1fr));
        gap: var(--gap-4);
        padding: var(--padding-2);
      }
      .swatch {
        border: var(--border-width) var(--border-style) var(--border-color);
        border-radius: var(--radius);
        overflow: hidden;
      }
      .field {
        border-bottom: var(--border-width) var(--border-style) var(--border-color);
        height: 4.5rem;
      }
      .token {
        font-family: monospace;
        font-size: 0.85rem;
        font-weight: 600;
        margin: var(--gap-2) var(--padding-3) 0;
      }
      .use {
        color: color-mix(in oklab, var(--color-text) 70%, transparent);
        font-size: 0.85rem;
        margin: var(--gap-1) var(--padding-3) var(--padding-3);
      }
    }
  </style>
</template>
```

### Theming

The theme comes from `color-scheme`, and may be overridden at any DOM level via the `Theme` component, or the `theme-light` / `theme-dark` classes, nested as deep as you want. Because the theme can come from a class, `light-dark()` can't be used for anything that needs to respond to those classes.

```gjs live preview no-shadow
import { Theme } from "nvp.ui/theme";
import { Button } from "nvp.ui/button";

<template>
  <Theme @name="light">
    <div class="strip">
      light
      <Button @variant="primary">Primary</Button>
      <Theme @name="dark">
        <div class="strip">
          dark, nested
          <Button @variant="primary">Primary</Button>
        </div>
      </Theme>
    </div>
  </Theme>

  <style>
    @scope {
      .strip {
        align-items: center;
        border-radius: var(--radius);
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-3);
        padding: var(--padding-4);
      }
    }
  </style>
</template>
```

## Typography

- Text uses `--font`, which is the platform's own sans-serif UI font. There are no webfonts.
- Code uses the browser's default monospace font. There isn't a token for this (yet).
- Line height is `--line-height`.
- Rendered markdown, and other text without classes, goes in an element with the `prose` class, from `nvp.ui/prose`.

```gjs live preview no-shadow
<template>
  <div class="specimens">
    <div class="row">
      <p class="meta">
        <span class="token">--font</span>
        <span class="spec">ui-sans-serif · the platform's own</span>
      </p>
      <p class="sample">Professional and sleek ember apps, quickly.</p>
    </div>
    <div class="row">
      <p class="meta">
        <span class="token">--line-height</span>
        <span class="spec">1.5rem</span>
      </p>
      <p class="sample body">
        Body text has a line height of 1.5rem, so long paragraphs have room to breathe, without any
        component needing to set its own line-height. This is a token, like everything else.
      </p>
    </div>
    <div class="row">
      <p class="meta">
        <span class="token">monospace</span>
        <span class="spec">browser default · code</span>
      </p>
      <p class="sample"><code>import { Button } from "nvp.ui/button";</code></p>
    </div>
  </div>

  <style>
    @scope {
      .specimens {
        display: grid;
        padding: var(--padding-2);
      }
      .row {
        border-top: var(--border-width) var(--border-style) var(--border-color);
        display: grid;
        gap: var(--gap-2);
        padding: var(--padding-4) 0;
      }
      .row:first-child {
        border-top: none;
      }
      .meta {
        align-items: baseline;
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-3);
        margin: 0;
      }
      .token {
        font-family: monospace;
        font-size: 0.85rem;
        font-weight: 600;
      }
      .spec {
        color: color-mix(in oklab, var(--color-text) 60%, transparent);
        font-size: 0.85rem;
      }
      .sample {
        font-size: 1.5rem;
        line-height: var(--line-height);
        margin: 0;
      }
      .sample.body {
        font-size: 1rem;
        max-width: 40rem;
      }
    }
  </style>
</template>
```

## Layout

### Spacing System

Spacing is based on `0.25rem`, with four steps each for gap and padding: `--gap-1` … `--gap-4` and `--padding-1` … `--padding-4`. Without a number, `--gap` is step 1, and `--padding` is step 2.

If you need something outside the scale, calculate it from the scale (e.g. `calc(2 * var(--padding-4))`), rather than writing a new literal.

```gjs live preview no-shadow
<template>
  <div class="steps">
    <span style="padding: var(--padding-1)">padding-1</span>
    <span style="padding: var(--padding-2)">padding-2</span>
    <span style="padding: var(--padding-3)">padding-3</span>
    <span style="padding: var(--padding-4)">padding-4</span>
  </div>

  <style>
    @scope {
      .steps {
        display: flex;
        align-items: flex-start;
        flex-wrap: wrap;
        gap: var(--gap-2);
        padding: var(--padding-2);
      }
      span {
        border: var(--border-width) var(--border-style) var(--border-color);
        border-radius: var(--radius);
        background: var(--surface-background-color, var(--color-page-background));
        font-size: 80%;
      }
    }
  </style>
</template>
```

### Grid & Breakpoints

There isn't a grid or breakpoint system, on purpose. Components adapt to their _container_ (the `Header` even looks at the aspect ratio), so the composition, whether that's flexbox, CSS grid, or the `ApplicationShell` regions, is left to your app.

## Elevation & Depth

| Level     | Treatment                                                        | Use                                  |
| --------- | ---------------------------------------------------------------- | ------------------------------------ |
| Flat      | Page background, no border                                       | Page body                            |
| Hairline  | 1px `--border-color` border                                      | Quiet outlines, dividers, table rows |
| Surface   | `.surface`, where each level of nesting is lighter               | Panels, cards, popovers, menus       |
| Elevation | `.elevation-sm` … `.elevation-xl2`, with a growing `drop-shadow` | Layers that float above their parent |

Never pick a background color for a panel. Nest `.surface` instead, and the color is figured out for you. How it works is that each level of nesting is assumed to be closer to the viewer, and mixes a few percent more white into `--color-page-background` via `color-mix(in oklab, …)`.

Elevation classes add the _feeling of distance_ -- the further apart two layers are, the bigger the shadow.

```gjs live preview no-shadow
<template>
  <div class="surface">
    surface
    <div class="surface">
      nested surface
      <div class="surface elevation-md">
        nested again, with elevation-md
      </div>
    </div>
  </div>

  <style>
    @scope {
      div {
        padding: var(--padding-4);
        border: var(--border-width) var(--border-style) var(--border-color);
        border-radius: var(--radius);
      }
    }
  </style>
</template>
```

## Shapes

- `--radius` is gently rounded, and never pill-shaped. Every component gets its corners from this one token, so changing it on `:root` changes the whole kit. Don't adjust the radius of individual components.
- Borders are `--border-width` `--border-style` in `--border-color`, which makes them thin and low-contrast.

Here is the same component with three values of `--radius`:

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";

<template>
  <div class="radii">
    <span style="--radius: 0"><Button>--radius: 0</Button></span>
    <span><Button>default</Button></span>
    <span style="--radius: 1rem"><Button>--radius: 1rem</Button></span>
  </div>

  <style>
    @scope {
      .radii {
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-4);
        padding: var(--padding-4);
      }
    }
  </style>
</template>
```

## Interaction

- Focus is a two-layer ring: an inner ring in `--ring-inner-color` (which inverts with the theme), and a `--ring-size` outer ring in `--ring-color`. It's only there on `:focus-visible`.
  Because of the ring's size, every interactive element needs at least `--padding-1` of space between it and any hard edge.
  When something touches the element, or a container clips it, use `--ring-shadow-inset`, which is the same ring, but inside the edge.
- Hover and press change the color via `color-mix()`, and grow or shrink a 1px shadow, so nothing changes position. Pressed (`:active`, `[aria-pressed="true"]`) mixes toward black, to look held down.
- Disabled is `[aria-disabled]`, so the element is still focusable and hoverable, with its color mixed toward `--color-disable-mix`. Disabled controls also need to explain _why_ they're disabled, so `Button`'s `@disabled` takes the reason, and shows it in a focusable tooltip.
- Transitions fade over `--fade-duration`, which is 0s with `prefers-reduced-motion`. Don't animate position, and don't loop animations.
- `--duration-scale` multiplies every duration and delay, and 0 turns motion off. New CSS multiplies its durations by it too. Loading indicators keep their own speed.
- For layering, use the z-index scale (`--z-hover`, `--z-focused`, `--z-site-nav`), rather than adding new z-index values.

Hover to see the color change, press Tab to see the focus ring, and hover the disabled button to see its reason:

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";

<template>
  <div class="states">
    <Button>Default</Button>
    <Button @variant="primary">Primary</Button>
    <Button @variant="secondary">Secondary</Button>
    <Button @variant="danger">Danger</Button>
    <Button
      @variant="primary"
      @disabled="Disabled, with the reason shown as a tooltip"
    >Disabled</Button>
  </div>

  <style>
    @scope {
      .states {
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-2);
        padding: var(--padding-4);
      }
    }
  </style>
</template>
```

## Gradients

There are two, and they're only for hero / marketing sections: `--gradient-hero` (blue → violet) and `--gradient-featured` (violet → indigo). Everything else is a flat color.

```gjs live preview no-shadow
<template>
  <div class="bars">
    <div style="background: var(--gradient-hero)">--gradient-hero</div>
    <div style="background: var(--gradient-featured)">--gradient-featured</div>
  </div>

  <style>
    @scope {
      .bars {
        display: grid;
        gap: var(--gap-2);
        padding: var(--padding-2);
      }
      .bars > div {
        border-radius: var(--radius);
        color: white;
        padding: var(--padding-2) var(--padding-3);
      }
    }
  </style>
</template>
```

## Components

Check if there's already a component before writing your own markup. All of the components below use the global tokens, and each has its own `--<component>-*` CSS variables, which default to the global tokens, for when you need to adjust only that component.

Variants are args that become attributes (`<Button @variant="primary">` renders `data-variant="primary"`), state is in `aria-*` attributes, and native attributes and modifiers are passed along via `...attributes`, so there aren't any framework-specific args for those.

Here are a few of them together:

```gjs live preview no-shadow
import { Avatar } from "nvp.ui/avatar";
import { BrowserWindow } from "nvp.ui/browser-window";
import { Button } from "nvp.ui/button";
import { ToggleButton } from "nvp.ui/toggle-button";
import { tracked } from "@glimmer/tracking";

const starred = tracked(false);
const toggle = () => starred.set(!starred.value);

<template>
  <BrowserWindow @os="mac" @url="https://your-app.example">
    <div class="screen">
      <div class="who">
        <Avatar @src="/images/sc2/nova.jpg" @alt="Nova" @size="small" />
        <p>Nova<br /><span class="quiet">Product designer</span></p>
      </div>
      <div class="row">
        <Button>Save</Button>
        <Button @variant="primary">Publish</Button>
        <Button @variant="danger">Delete</Button>
        <ToggleButton @pressed={{starred.value}} @onClick={{toggle}}>
          {{if starred.value "★ Starred" "☆ Star"}}
        </ToggleButton>
      </div>
    </div>
  </BrowserWindow>

  <style>
    @scope {
      .screen {
        display: grid;
        gap: var(--gap-4);
        padding: var(--padding-4);
      }
      .who {
        align-items: center;
        display: flex;
        gap: var(--gap-3);
      }
      .who p {
        font-weight: 600;
        margin: 0;
      }
      .quiet {
        color: color-mix(in oklab, var(--color-text) 65%, transparent);
        font-size: 0.85rem;
        font-weight: 400;
      }
      .row {
        display: flex;
        flex-wrap: wrap;
        gap: var(--gap-2);
      }
    }
  </style>
</template>
```

### Structure

`ApplicationShell` is the layout for the whole page, with regions for the header, navigation, and content, and a built-in mobile menu. Everything else goes inside of it.

`Header` is the site header, on `--header-background`, and layered at `--z-site-nav`. With `@position="auto"`, its container decides if it's at the top or the bottom.

`Navigation` and `NavigationList` make up the sidebar navigation, where `Navigation` is the container, and `NavigationList` is a titled group of links. The current page and hover styles are based on the accent tokens, and can be changed with `--navigation-*` / `--navigation-list-*`.

`PoliteSticky` makes sticky headers and footers slide out of the way as you scroll into the content, and come back when you scroll the other way.

### Cards & containers

There isn't a `Card` component, on purpose, because a card is a composition. Everything panel-shaped (cards, popovers, menus) is built the same way: a `.surface` (plus `elevation-sm` if it should float), a thin border, `--radius` corners, and padding from the scale.

Body text in a card is softened by mixing `--color-text` toward transparent. Grids of cards use `auto-fit` / `minmax` columns with `--gap-4` between them, so that cards wrap instead of shrinking.

```gjs live preview no-shadow
<template>
  <ul class="cards">
    <li class="surface elevation-sm">
      <h3>A surface</h3>
      <p>The background is derived from the page background, and never picked by hand.</p>
    </li>
    <li class="surface elevation-sm">
      <h3>A thin border</h3>
      <p>It doesn't need to stand out, because the surface does the separating.</p>
    </li>
    <li class="surface elevation-sm">
      <h3>Tokens</h3>
      <p>Radius, padding, and gaps come from the scales, so cards change along with the rest of the
        kit.</p>
    </li>
  </ul>

  <style>
    @scope {
      .cards {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(min(100%, 14rem), 1fr));
        gap: var(--gap-4);
        margin: 0;
        padding: var(--padding-2);
        list-style: none;
      }
      li {
        padding: calc(1.25 * var(--padding-4));
        border: var(--border-width) var(--border-style) var(--border-color);
        border-radius: var(--radius);
      }
      h3 {
        margin: 0 0 var(--gap-2);
      }
      p {
        margin: 0;
        color: color-mix(in oklab, var(--color-text) 80%, transparent);
      }
    }
  </style>
</template>
```

### Actions

`Button` is the component that the other interactive elements are based on. It has the variants `primary` / `secondary` / `danger` via `@variant`, icons via `@start` / `@end` or named blocks, and `@disabled` takes a _reason_ (string or component), which is shown in a focusable tooltip. All its states are `color-mix()`ed -- see [Interaction](#interaction).

`ToggleButton` is a `Button` that manages `aria-pressed`, and looks held down while it's pressed.

`Menu` is a popover menu, where the trigger is a `Button`, the popover is a `.surface`, and the items have the same states as buttons.

`Tabs` share the button styles, and the selected tab is visually connected to its panel (the panel's border runs under the active tab).

`ExternalLink` is an anchor for leaving the site, with an icon that says so, and safe `rel` defaults.

### Content

`Avatar` is an image that falls back to initials. The size, border, and background are set via `--avatar-*`.

`Timeline` is an ordered list (`role="list"` / `listitem`) of dots and content, vertical or `@horizontal`. The `@status` of each item (complete / current) is what colors its dot.

`BrowserWindow` is a fake browser window for demos and screenshots, themeable via `--browser-window-*`.

`Callout` is a box for content that should stand out, as a `tip`, `important`, `warning`, or `danger`. Each variant has its own icon and title, so the color is never the only difference.

`ProgressCircle` is a circular progress indicator in `--color-primary`.

`Theme` sets the theme for part of the page, and `ThemeToggle` lets the user switch it.

## Do

- Use the tokens, instead of hardcoding colors, radii, spacing, shadows, or durations.
- Nest `.surface`, instead of picking backgrounds for panels.
- Use `color-mix()` with the base tokens for state colors.
- Use `aria-*` attributes for state, and give disabled controls a reason.
- Keep at least `--padding-1` between interactive elements and hard edges, because the focus ring needs the space.
- Check every screen in both light and dark.

## Don't

- Don't add webfonts.
- Don't use `light-dark()` where class-based theming needs to work.
- Don't remove or shrink focus rings.
- Don't animate position, or add looping animations.
- Don't add z-index values outside the scale.
- Don't add hues outside the token set.

## Iteration Guide

1. Try to compose something from the components above before writing new markup.
2. New components define their own `--<component>-*` variables, which default to the global tokens (and never to literals), so that they follow the theme and radius.
3. Variants are attributes (`data-*` from args), and states are `aria-*`.
4. Pass along native attributes and modifiers with `...attributes`.
5. Every docs page is checked with axe, in both light and dark, on every change, so new UI needs to pass both.

## Known Gaps

- There isn't a monospace font token yet, so code uses the browser's default.
- There isn't a grid or breakpoint system. This is on purpose, since everything is based on containers, but it does mean that layout conventions live in your app, rather than in the kit.
- Fading is the only motion, and `--fade-duration` is the only named duration. There's no shared easing.
- The two gradients are the only decoration, and only for hero / marketing sections.
