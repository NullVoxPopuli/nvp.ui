# ThemeToggle

Switches the page between light and dark mode.

```gjs live preview no-shadow
import { ThemeToggle } from "nvp.ui/theme-toggle";

<template>
  <div class="demo">
    <ThemeToggle />
    <ThemeToggle class="bigger" />
    <ThemeToggle class="big" />
  </div>

  <style>
    .demo {
      display: flex;
      gap: 0.5rem;
      justify-content: center;
      align-items: center;

      .bigger label {
        height: 3rem;
      }
      .big label {
        height: 5rem;
      }
    }
  </style>
</template>
```

It starts with the user's preferred color scheme, and updates when anything else changes the [color scheme](https://ember-primitives.pages.dev/6-utils/color-scheme).

## Installation

```bash
pnpm add nvp.ui
```

## Anatomy

```js
import { ThemeToggle } from "nvp.ui/theme-toggle";
```

```gjs
import { ThemeToggle } from "nvp.ui/theme-toggle";

<template><ThemeToggle /></template>
```

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/theme-toggle"
    @name="Signature"
  />
</template>
```

### State Attributes

none

### Styling

Public selectors:

|            key            | description                                  |
| :-----------------------: | :------------------------------------------- |
| `.nvp__site-theme-toggle` | Wrapper element around the underlying switch |

## Accessibility

See [`Switch`](https://ember-primitives.pages.dev/3-components/switch)

### Keyboard Interactions

|       key        | description                   |
| :--------------: | :---------------------------- |
| <kbd>Space</kbd> | Toggles the component's state |
