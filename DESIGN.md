---
version: 1
name: nvp-ui-design
description: A professional, sleek interface system for Ember apps. Small corner radii, 1px low-contrast borders, high-contrast text in the system font, and short transitions. Depth comes from surfaces and drop shadows, not from gradients or blur. Light and dark themes follow color-scheme, with overrides for each subtree. Every token below is a CSS custom property from src/components/variables.css (colors.primary is --color-primary, rounded.radius is --radius, and so on). If this file and that CSS disagree, the CSS is correct.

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
  button: "rgb(40, 40, 40)"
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

components:
  button:
    import: "nvp.ui/button"
    backgroundColor: "{colors.button}"
    textColor: "{colors.text}"
    rounded: "{rounded.radius}"
    padding: "{spacing.padding-1} {spacing.padding-3}"
    variants: "primary | secondary | danger; backgroundColor is {colors.primary} / {colors.secondary} / {colors.danger}"
    states: "hover/pressed/disabled are color-mix() derivations; disabled via [aria-disabled] with a reason tooltip"
    cssApi: "--button-*"
  toggle-button:
    import: "nvp.ui/toggle-button"
    extends: "{components.button}"
    states: "[aria-pressed='true'] looks held down, like :active"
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
    pattern: "built from a .surface; the kit has no Card component"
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
    behavior: "slides a sticky header or footer out of view on scroll"
  avatar:
    import: "nvp.ui/avatar"
    rounded: "50%"
    cssApi: "--avatar-*"
  timeline:
    import: "nvp.ui/timeline"
    dot: "status colors derive from {colors.primary}"
    cssApi: "--timeline-*"
  browser-window:
    import: "nvp.ui/browser-window"
    cssApi: "--browser-window-*"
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

The design reference for `nvp.ui`, for people and AI agents who build apps with it.
It follows the [DESIGN.md](https://getdesign.md) convention.

The token values come from
[`src/components/variables.css`](https://github.com/NullVoxPopuli/nvp.ui/blob/main/src/components/variables.css).
If this document and that file disagree, the CSS is correct.

> The examples are live on the
> [docs site](https://ui.nullvoxpopuli.com/Docs/1-get-started/design).

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";

<template>
  <div class="hero">
    <p class="kicker">nvp.ui</p>
    <p class="display">Professional, sleek, token-driven.</p>
    <p class="sub">
      Accessible Ember components, in light and dark themes.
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

nvp.ui looks professional and sleek: small corner radii, 1px low-contrast borders, high-contrast text in the system font, and short transitions.

- The page background is near neutral in both themes. The accents are cyan, periwinkle, and pink.
- Depth comes from surfaces and drop shadows, not from gradients or blur.
- To re-theme the kit, override its tokens on `:root`.
- Hover, pressed, and disabled colors are `color-mix()` derivations of the base tokens.
- Each subtree can have its own theme.

## Colors

Each color token names a role:

| Token                     | Light                                                                  | Dark                                                                  | Use                                       |
| ------------------------- | ---------------------------------------------------------------------- | --------------------------------------------------------------------- | ----------------------------------------- |
| `--color-page-background` | ![light page background](https://placehold.co/48x24/eeeeee/eeeeee.png) | ![dark page background](https://placehold.co/48x24/111111/111111.png) | Page background, and the base of surfaces |
| `--color-text`            | ![light text](https://placehold.co/48x24/121212/121212.png)            | ![dark text](https://placehold.co/48x24/ffffff/ffffff.png)            | Body text                                 |
| `--color-primary`         | ![light primary](https://placehold.co/48x24/88cdff/88cdff.png)         | ![dark primary](https://placehold.co/48x24/00cdff/00cdff.png)         | Primary actions, accents, `accent-color`  |
| `--color-secondary`       | ![light secondary](https://placehold.co/48x24/aaaaff/aaaaff.png)       | ![dark secondary](https://placehold.co/48x24/5555ff/5555ff.png)       | Secondary actions                         |
| `--color-danger`          | ![light danger](https://placehold.co/48x24/ff66bb/ff66bb.png)          | ![dark danger](https://placehold.co/48x24/ee0055/ee0055.png)          | Destructive actions                       |
| `--border-color`          | ![light border](https://placehold.co/48x24/efefef/efefef.png)          | ![dark border](https://placehold.co/48x24/222222/222222.png)          | Borders                                   |

Do not add new hues. Derive colors from these tokens with `color-mix()`.
The swatches follow the active theme:

```gjs live preview no-shadow
<template>
  <div class="palette">
    <div class="swatch">
      <div class="field" style="background: var(--color-page-background)"></div>
      <p class="token">--color-page-background</p>
      <p class="use">Page background, and the base of surfaces</p>
    </div>
    <div class="swatch">
      <div class="field" style="background: var(--color-text)"></div>
      <p class="token">--color-text</p>
      <p class="use">Body text</p>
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
      <p class="use">Borders</p>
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

The theme follows `color-scheme`. To override it for a subtree, use the `Theme` component, or the
`theme-light` or `theme-dark` class. Themes can nest.

Both set `color-scheme`, so `light-dark()` colors follow them.
`prefers-color-scheme` media queries do not.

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

- Text uses `--font`, the sans-serif UI font of the platform. Do not add webfonts.
- Code uses the default monospace font of the browser. There is no token for it.
- Component text uses `--line-height`.

```gjs live preview no-shadow
<template>
  <div class="specimens">
    <div class="row">
      <p class="meta">
        <span class="token">--font</span>
        <span class="spec">ui-sans-serif · the platform's own</span>
      </p>
      <p class="sample">Professional and sleek Ember apps, quickly.</p>
    </div>
    <div class="row">
      <p class="meta">
        <span class="token">--line-height</span>
        <span class="spec">1.5rem baseline rhythm</span>
      </p>
      <p class="sample body">
        Body copy at this line height. Components read it from the token, so you can change it in
        one place.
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

The `gap` and `padding` scales have four steps each: `--gap-1` to `--gap-4`, and `--padding-1` to
`--padding-4`. Each step adds `0.25rem`. `--gap` is step 1, and `--padding` is step 2.

For other sizes, multiply a token, for example `calc(2 * var(--padding-4))`.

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

There is no grid or breakpoint system. Components that adapt, such as `Header`, use container
queries. Lay out the app with flexbox, CSS grid, and `ApplicationShell`.

## Elevation & Depth

| Level     | Treatment                                                | Use                                  |
| --------- | -------------------------------------------------------- | ------------------------------------ |
| Flat      | Page background, no border                               | Page body                            |
| Hairline  | 1px `--border-color` border                              | Outlines, dividers, table rows       |
| Surface   | `.surface`, lighter at each nesting level                | Panels, cards, popovers, menus       |
| Elevation | `.elevation-sm` to `.elevation-xl2`, with larger shadows | Layers that float above their parent |

Do not set a background color on a panel. Use `.surface`, which mixes more white into
`--color-page-background` at each nesting level.
Elevation classes go on a `.surface`.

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

- `--radius` sets the corners of buttons, menus, panels, and most other components.
  Change it on `:root`, not on each component.
- Borders use `--border-width`, `--border-style`, and `--border-color`.

The same button with three values of `--radius`:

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

- **Focus**: a two-layer ring, on `:focus-visible` only.
  Leave at least `--padding-1` between an interactive element and anything that clips it,
  or use `--ring-shadow-inset`.
  See [Focus management](https://ui.nullvoxpopuli.com/Docs/2-accessibility/focus-management#the-focus-ring).
- **Hover and press**: the color changes with `color-mix()`, and the shadow grows or shrinks by 1px.
  `[aria-pressed="true"]` looks the same as `:active`.
- **Disabled**: use `aria-disabled`, which keeps the control focusable, and give the reason.
  `@disabled` on `Button` takes the reason and shows it in a tooltip.
- **Motion**: fades use `--fade-duration`, which is `0s` with `prefers-reduced-motion`.
  Animate position only to show where something goes, as `TileTree` does.
  Loop an animation only for an effect or a loading state.
- **Layers**: use `--z-hover`, `--z-focused`, and `--z-site-nav`. Do not add z-index values.

Hover, focus, and press these buttons:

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

Use gradients only on hero and marketing sections. There are two:
`--gradient-hero` (blue to violet) and `--gradient-featured` (violet to indigo).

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

Use these components before you write your own markup. They share some conventions:

- They use the global tokens. Most also have `--<component>-*` CSS variables for local changes.
- A variant is an argument that sets a `data-*` attribute:
  `<Button @variant="primary">` renders `data-variant="primary"`.
- State is in `aria-*` attributes where one exists.
- `...attributes` passes attributes and modifiers to the element.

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

**`ApplicationShell`**: the page layout, with a header, navigation, content, and a mobile menu.

**`Header`**: the site header. With `@position="auto"`, it moves to the bottom of a narrow or tall
container.

**`Navigation`** and **`NavigationList`**: sidebar navigation. `Navigation` is the `<nav>`, and each
`NavigationList` is a group of links with an optional label.

**`PoliteSticky`**: a modifier that slides a sticky header or footer out of view on scroll, and back
when the scroll direction changes.

### Cards & containers

There is no `Card` component. Build cards and other panels from a `.surface`, a 1px border,
`--radius`, and padding from the scale. Add `elevation-sm` if the panel floats.
For card grids, use `auto-fit` and `minmax()` columns with a `--gap-4` gap.

```gjs live preview no-shadow
<template>
  <ul class="cards">
    <li class="surface elevation-sm">
      <h3>A surface</h3>
      <p>The background comes from the nesting level.</p>
    </li>
    <li class="surface elevation-sm">
      <h3>A border</h3>
      <p>1px, in --border-color.</p>
    </li>
    <li class="surface elevation-sm">
      <h3>Tokens</h3>
      <p>The radius, padding, and gaps follow the global tokens.</p>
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

**`Button`**: `@variant` is `primary`, `secondary`, or `danger`. `@disabled` takes the reason, as a
string or a component. Icons go in `@start` and `@end`, or in the blocks with the same names.

**`ToggleButton`**: a `Button` with `aria-pressed`.

**`Menu`**: a button that opens a popover menu.

**`Tabs`**: a row of tabs that selects a panel.

**`ExternalLink`**: a link that opens in a new tab, with an icon and a safe `rel`.

### Content

**`Avatar`**: a round user image that falls back to initials or an icon.

**`Timeline`**: a list of events or steps, vertical or `@horizontal`. `@status` sets the dot color.

**`BrowserWindow`**: a mock browser frame for demos and screenshots.

**`ProgressCircle`**: a ring that fills with `--color-primary`.

**`Theme`** and **`ThemeToggle`**: `Theme` sets the theme of a subtree. `ThemeToggle` lets the user
switch the theme of the page.

## Do

- Use tokens for colors, radii, spacing, shadows, and durations.
- Nest `.surface` for panel backgrounds.
- Derive state colors with `color-mix()`.
- Give each disabled control a reason.
- Leave space for the focus ring.
- Check each screen in both themes.

## Don't

- Don't add webfonts.
- Don't use `prefers-color-scheme` media queries. They ignore `Theme` and `ThemeToggle`.
- Don't remove or shrink the focus ring.
- Don't add z-index values or hues.

## Adding a component

1. Build it from existing components where you can.
2. Define its `--<component>-*` CSS variables from the global tokens, not from literal values.
3. Set variants with `data-*` attributes, and state with `aria-*` attributes.
4. Pass attributes and modifiers through with `...attributes`.
5. Add a docs page. The tests run an axe audit on every docs page in both themes.

## Known gaps

- There is no monospace font token.
- There are no shared easing tokens, and `--fade-duration` is the only duration token.
