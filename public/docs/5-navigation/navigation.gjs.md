# Navigation

A `<nav>` that takes care of its own layout and responsiveness, no matter what
renders it. Usually, what goes in it is one or more
[NavigationList](/Docs/5-navigation/navigation-list)s. The sidebar of this docs
site (as well as the mobile tray) is a `<Navigation>` built from the docs
manifest that kolay provides.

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

## Responsiveness

`<Navigation>` is sticky and scrolls its own overflow, so long navs don't push
the page around:

- it sticks `--navigation-top` below the top of the viewport (default `0px`),
  and is at most as tall as what's left of the viewport
- inside a size container (like `<ApplicationShell>`), it's at least
  `--navigation-min-width` (default `14rem`) on wide containers, and has less
  padding on narrow ones (like the shell's mobile tray)

## Working with ApplicationShell

The [ApplicationShell](/Docs/3-layout/application-shell) decides _where_ the
navigation goes: in the sidebar when it's wide, or in the mobile tray behind a
hamburger when it's narrow. It also sets `--navigation-top` to the height of its
sticky header, so that a `<Navigation>` in the `<:nav>` block sticks right below
the header.

Everything about the box itself (stickiness, overflow, padding, width) belongs to
`<Navigation>`. The shell doesn't style the contents of the nav at all.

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

- renders a real `<nav>`, so assistive technology announces it as a
  navigation landmark
- pass an `aria-label` whenever a page has more than one `<nav>`

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/navigation" @name="Signature" />
</template>
```

### CSS Custom Properties

|           Property            |                Default                | Description                                            |
| :---------------------------: | :-----------------------------------: | :----------------------------------------------------- |
|      `--navigation-top`       |                 `0px`                 | Sticky offset from the viewport top (set by the shell) |
|    `--navigation-padding`     | `1.5rem 1rem 2rem 1.25rem` (via gaps) | Padding on wide containers                             |
| `--navigation-padding-narrow` |     `1.25rem 0.75rem` (via gaps)      | Padding on narrow containers (e.g. the mobile tray)    |
|   `--navigation-min-width`    |                `14rem`                | Minimum width on wide containers                       |

### CSS Classes

|       Class        | Description |
| :----------------: | :---------- |
| `.nvp__navigation` | The `<nav>` |
