# StickyFooter

The `<StickyFooter />` component is a page layout with a footer. When the
content is short, the footer is at the bottom of the window. When the content
is long, the footer is after the content.

It is a styled wrapper around the [StickyFooter from ember-primitives][primitive].
The primitive scrolls inside a parent with a set height. This one lets the page
scroll, so that a phone can hide its browser bars on scroll.

[primitive]: https://ember-primitives.pages.dev/4-layouts/sticky-footer

```gjs live preview no-shadow
import { ExternalLink, StickyFooter } from "nvp.ui";

<template>
  <div class="demo-frame">
    <StickyFooter>
      <:content>
        <main class="demo-content">
          <h2>my-app</h2>
          <p>Short content. The footer stays at the bottom.</p>
        </main>
      </:content>
      <:left>
        <span>Made by <a href="https://nullvoxpopuli.com">NullVoxPopuli</a></span>
      </:left>
      <:right>
        <ExternalLink href="https://github.com/NullVoxPopuli/nvp.ui">GitHub</ExternalLink>
        <ExternalLink href="https://github.com/sponsors/NullVoxPopuli">Sponsor</ExternalLink>
      </:right>
    </StickyFooter>
  </div>

  <style>
    @scope {
      .demo-frame {
        /* In an app, the default of 100dvh fills the window */
        --sticky-footer-min-height: 16rem;
        --sticky-footer-max-width: 40rem;

        border: 1px solid light-dark(rgba(0, 0, 0, 0.15), rgba(255, 255, 255, 0.1));
        border-radius: 0.5rem;
      }
      .demo-content {
        max-width: 40rem;
        margin: 0 auto;
        padding: 1rem;
      }
    }
  </style>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## API Reference

```gjs live no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/sticky-footer"
    @name="Signature"
  />
</template>
```

### State Attributes

none

### Custom Properties

Set these on the layout or on any ancestor.

|              key               | default               | description                                               |
| :----------------------------: | :-------------------- | :-------------------------------------------------------- |
|  `--sticky-footer-min-height`  | `100dvh`              | The height that the footer stays at the bottom of         |
|  `--sticky-footer-max-width`   | `none`                | The width of the footer content, to line up with the page |
|   `--sticky-footer-padding`    | `1.5rem 1rem`         | The padding of the footer                                 |
|     `--sticky-footer-gap`      | `0.5rem 1.5rem`       | The space between the items in the footer                 |
|    `--sticky-footer-color`     | the text color at 70% | The color of the text and the links                       |
| `--sticky-footer-border-color` | the text color at 12% | The color of the line above the footer                    |

### Styling

Public selectors:

|             key              | description                                   |
| :--------------------------: | :-------------------------------------------- |
|    `.nvp__sticky-footer`     | The wrapper around the content and the footer |
|  `.nvp__sticky-footer__bar`  | The `<footer>` element                        |
| `.nvp__sticky-footer__inner` | The row in the footer, with the max width     |
| `.nvp__sticky-footer__left`  | Container for the start of the footer         |
| `.nvp__sticky-footer__right` | Container for the end of the footer           |
