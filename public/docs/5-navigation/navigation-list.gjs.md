# NavigationList

A navigation list is a labelled `<ul>`, with spacing between the links, styles for
hover and the current page, and an uppercase label when `@label` is passed. You
bring your own `<li>`s and links -- plain `<a>`, `<LinkTo>`, and ember-primitives
links all work.

To make a navigation landmark, wrap one or more lists in
[Navigation](/Docs/5-navigation/navigation) (or your own `<nav>`). The sidebar of
this docs site is a `<Navigation>` with one `<NavigationList>` per group.

```gjs live preview no-shadow
import { NavigationList } from "nvp.ui/navigation-list";
import { tracked } from "@glimmer/tracking";

const current = tracked("#intro");
const ariaCurrent = (href) => (current.value === href ? "page" : undefined);
const goTo = (href, event) => {
  event.preventDefault();
  current.set(href);
};

const Link = <template>
  <a href={{@href}} aria-current={{ariaCurrent @href}} {{on "click" (fn goTo @href)}}>{{yield}}</a>
</template>;

<template>
  <NavigationList @label="Get started">
    <li><Link @href="#intro">Intro</Link></li>
    <li><Link @href="#theme">Theme</Link></li>
    <li><Link @href="#surfaces">Surfaces</Link></li>
  </NavigationList>
  <NavigationList @label="Components">
    <li><Link @href="#button">Button</Link></li>
    <li><Link @href="#menu">Menu</Link></li>
    <li><Link @href="#timeline">Timeline</Link></li>
  </NavigationList>

  <style>
    @scope {
      .nvp__navigation-list {
        max-width: 14rem;
      }
    }
  </style>
</template>
```

Lists that follow each other have space between them, so you can stack several
labelled lists without any wrapper elements.

## Marking the current page

Give the link to the current page an `aria-current` attribute. This is both how
assistive technology knows which page you're on, _and_ what the styles use. Links
with an `active` class are highlighted as well, for link components that set one
(like ember's `<LinkTo>`).

```gjs live preview no-shadow
import { NavigationList } from "nvp.ui/navigation-list";

<template>
  <NavigationList aria-label="Demo: current page">
    <li><a href="#overview">Overview</a></li>
    <li><a href="#usage" aria-current="page">Usage</a></li>
    <li><a href="#api">API</a></li>
  </NavigationList>

  <style>
    @scope {
      .nvp__navigation-list {
        max-width: 14rem;
      }
    }
  </style>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Anatomy

```gjs
import { NavigationList } from "nvp.ui/navigation-list";

<template>
  <NavigationList @label="Group label">
    <li><a href="/somewhere">Link goes here</a></li>
  </NavigationList>
</template>
```

The component renders (at most) two sibling elements: the label `<span>` (only
when `@label` is passed), and the `<ul>`, which is where `...attributes` go.

## Accessibility

- `@label` is associated with the list via a unique id + `aria-labelledby`, so
  screen readers announce the list by its group name
  (e.g. "Get started, list, 3 items")
- the label is styled text, and not a heading, so it doesn't affect the heading
  outline of the page
- prefer `aria-current="page"` on the current link, because then the highlight and
  the announced state come from the same attribute
- a list is not a landmark, so wrap your lists in
  [Navigation](/Docs/5-navigation/navigation) (or your own `<nav>`) so that
  assistive technology can jump to them

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/navigation-list"
    @name="Signature"
  />
</template>
```

### CSS Custom Properties

|                Property                |                  Default                  | Description                           |
| :------------------------------------: | :---------------------------------------: | :------------------------------------ |
|    `--navigation-list-label-color`     |  `color-mix(… var(--color-text) 65% …)`   | Section label color                   |
|     `--navigation-list-link-color`     |  `color-mix(… var(--color-text) 78% …)`   | Resting link color                    |
|  `--navigation-list-hover-background`  |   `color-mix(… var(--color-text) 7% …)`   | Link hover background                 |
| `--navigation-list-current-background` | `color-mix(… var(--color-primary) 24% …)` | Current-page link background          |
|    `--navigation-list-section-gap`     |          `calc(12 * var(--gap))`          | Gap between consecutive lists         |
|     `--navigation-list-label-gap`      |              `var(--gap-4)`               | Gap between a label and its list      |
|      `--navigation-list-item-gap`      |         `calc(2.5 * var(--gap))`          | Gap between links                     |
|       `--navigation-list-indent`       |              `var(--gap-2)`               | List indentation under the label      |
|    `--navigation-list-item-padding`    |       derived from `--padding-1/2`        | Link padding (makes the hover "chip") |
|    `--navigation-list-item-radius`     |         `calc(2 * var(--radius))`         | Link corner radius                    |

### CSS Classes

|             Class              | Description                 |
| :----------------------------: | :-------------------------- |
|    `.nvp__navigation-list`     | The `<ul>`                  |
| `.nvp__navigation-list__label` | The uppercase section label |
