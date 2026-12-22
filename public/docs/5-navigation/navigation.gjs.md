# Navigation

A `<nav>` for a sidebar or a mobile menu. Put [NavigationList](/Docs/5-navigation/navigation-list)s in it.

```gjs live preview no-shadow
import { Navigation } from "nvp.ui/navigation";
import { NavigationList } from "nvp.ui/navigation-list";

<template>
  <Navigation aria-label="Demo: documentation">
    <NavigationList @label="Get started">
      <li><a href="#intro" aria-current="page">Intro</a></li>
      <li><a href="#theme">Theme</a></li>
    </NavigationList>
    <NavigationList @label="Components">
      <li><a href="#button">Button</a></li>
      <li><a href="#menu">Menu</a></li>
    </NavigationList>
  </Navigation>

  <style>
    @scope {
      .nvp__navigation {
        max-width: 16rem;
        border: var(--border-width) var(--border-style) var(--border-color);
        border-radius: calc(2 * var(--radius));
      }
    }
  </style>
</template>
```

## Scrolling and width

- The nav is sticky, and scrolls when it is taller than the viewport.
- `--navigation-top` is the space above it, for example for a sticky header.
- In a container wider than 768px, it is at least `--navigation-min-width` wide. In a narrower one, it has less padding.

## Working with ApplicationShell

Put `<Navigation>` in the `<:nav>` block of an [ApplicationShell](/Docs/3-layout/application-shell).
The shell shows it in the sidebar or the mobile menu, and sets `--navigation-top` to the height of its header.

```gjs
<ApplicationShell>
  <:nav>
    <Navigation aria-label="Documentation">
      <NavigationList @label="Get started">
        ...
      </NavigationList>
    </Navigation>
  </:nav>
  ...
</ApplicationShell>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

If the page has more than one `<nav>`, give each an `aria-label`.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/navigation" @name="Signature" />
</template>
```

### CSS Custom Properties

|           Property            |                Default                | Description                                  |
| :---------------------------: | :-----------------------------------: | :------------------------------------------- |
|      `--navigation-top`       |                 `0px`                 | space above the sticky nav. Set by the shell |
|    `--navigation-padding`     | `1.5rem 1rem 2rem 1.25rem` (via gaps) | padding in wide containers                   |
| `--navigation-padding-narrow` |     `1.25rem 0.75rem` (via gaps)      | padding in narrow containers                 |
|   `--navigation-min-width`    |                `14rem`                | minimum width in wide containers             |

### CSS Classes

|       Class        | Description |
| :----------------: | :---------- |
| `.nvp__navigation` | the `<nav>` |
