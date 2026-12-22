# NavigationList

A list of links, with an optional label. It is a `<ul>`, so you write the `<li>`s and the links.

Put one or more lists in a [Navigation](/Docs/5-navigation/navigation), or in your own `<nav>`.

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

Lists that follow each other have space between them.

## Marking the current page

Set `aria-current="page"` on the link to the current page. This sets the style, and tells screen readers which link is current.
Links with an `active` class, such as Ember's `<LinkTo>`, get the same style.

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

`...attributes` go on the `<ul>`.

## Accessibility

- `@label` names the list with `aria-labelledby`, so screen readers announce it with the list.
- The label is a `<span>`, not a heading, so it is not in the heading outline.
- A list is not a landmark. Use a `<nav>` around it.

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

|                Property                |                  Default                  | Description                        |
| :------------------------------------: | :---------------------------------------: | :--------------------------------- |
|    `--navigation-list-label-color`     |  `color-mix(… var(--color-text) 65% …)`   | label color                        |
|     `--navigation-list-link-color`     |  `color-mix(… var(--color-text) 78% …)`   | link color                         |
|  `--navigation-list-hover-background`  |   `color-mix(… var(--color-text) 7% …)`   | link background on hover           |
| `--navigation-list-current-background` | `color-mix(… var(--color-primary) 24% …)` | background of the current link     |
|    `--navigation-list-section-gap`     |          `calc(12 * var(--gap))`          | gap between two lists              |
|     `--navigation-list-label-gap`      |              `var(--gap-4)`               | gap between the label and the list |
|      `--navigation-list-item-gap`      |         `calc(2.5 * var(--gap))`          | gap between links                  |
|       `--navigation-list-indent`       |              `var(--gap-2)`               | indent of the list under the label |
|    `--navigation-list-item-padding`    |       derived from `--padding-1/2`        | link padding                       |
|    `--navigation-list-item-radius`     |         `calc(2 * var(--radius))`         | link corner radius                 |

### CSS Classes

|             Class              | Description |
| :----------------------------: | :---------- |
|    `.nvp__navigation-list`     | the `<ul>`  |
| `.nvp__navigation-list__label` | the label   |
