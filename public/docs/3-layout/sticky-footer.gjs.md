# StickyFooter

A page layout with a footer. The footer sits at the bottom of the window when the content is short, and after the content when it is long.

It is a styled [StickyFooter from ember-primitives][primitive] that scrolls with the page, not inside a parent with a set height.

[primitive]: https://ember-primitives.pages.dev/4-layouts/sticky-footer

```gjs live preview no-shadow
import { ExternalLink } from "nvp.ui/external-link";
import { StickyFooter } from "nvp.ui/sticky-footer";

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

## Long content

Scroll to the end of the box to see the footer.

The layout fills the window by default. In a box that scrolls, like this one, set `--sticky-footer-min-height` to the height of the box.

```gjs live preview no-shadow
import { ExternalLink } from "nvp.ui/external-link";
import { StickyFooter } from "nvp.ui/sticky-footer";

<template>
  <div class="demo-scroll" tabindex="0" role="region" aria-label="Long content demo">
    <StickyFooter>
      <:content>
        <main class="demo-content">
          <h2>my-app</h2>
          <p>Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor
            incididunt ut labore et dolore magna aliqua.</p>
          <p>Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex
            ea commodo consequat.</p>
          <p>Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat
            nulla pariatur.</p>
          <p>Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt
            mollit anim id est laborum.</p>
          <p>Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque
            laudantium, totam rem aperiam.</p>
          <p>Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia
            consequuntur magni dolores.</p>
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
      .demo-scroll {
        /* The box scrolls, so the layout is as tall as the box */
        --sticky-footer-min-height: 16rem;
        --sticky-footer-max-width: 40rem;

        height: 16rem;
        overflow-y: auto;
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

## With Polite Sticky

Put a header with [`politeSticky`](/Docs/3-layout/polite-sticky) in the `content` block.

```gjs live preview no-shadow
import { ExternalLink } from "nvp.ui/external-link";
import { Header } from "nvp.ui/header";
import { StickyFooter } from "nvp.ui/sticky-footer";
import { politeSticky } from "nvp.ui/polite-sticky";

<template>
  <div class="demo-scroll" tabindex="0" role="region" aria-label="Polite header demo">
    <StickyFooter>
      <:content>
        <Header @position="top" {{politeSticky}}>
          <:left><strong>my-app</strong></:left>
          <:right><a href="#about">About</a></:right>
        </Header>
        <main class="demo-content">
          <p>Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor
            incididunt ut labore et dolore magna aliqua.</p>
          <p>Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex
            ea commodo consequat.</p>
          <p>Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat
            nulla pariatur.</p>
          <p>Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt
            mollit anim id est laborum.</p>
          <p>Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque
            laudantium, totam rem aperiam.</p>
          <p>Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia
            consequuntur magni dolores.</p>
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
      .demo-scroll {
        /* The box scrolls, so the layout is as tall as the box */
        --sticky-footer-min-height: 16rem;
        --sticky-footer-max-width: 40rem;

        height: 16rem;
        overflow-y: auto;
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

Do not put `politeSticky` on `<StickyFooter>`. Attributes and modifiers go on the wrapper, so the whole layout would stick.
For a footer that is always in reach, use `<Header @position="bottom">`, or a `<footer>` with `politeSticky`.

## Installation

```bash
pnpm add nvp.ui
```

## API Reference

```gjs live preview no-shadow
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

|              key               | default               | description                             |
| :----------------------------: | :-------------------- | :-------------------------------------- |
|  `--sticky-footer-min-height`  | `100dvh`              | the minimum height of the layout        |
|  `--sticky-footer-max-width`   | `none`                | the maximum width of the footer content |
|   `--sticky-footer-padding`    | `1.5rem 1rem`         | the footer padding                      |
|     `--sticky-footer-gap`      | `0.5rem 1.5rem`       | the gap between footer items            |
|    `--sticky-footer-color`     | the text color at 70% | the color of the text and links         |
| `--sticky-footer-border-color` | the text color at 12% | the color of the top border             |

### Styling

Public selectors:

|             key              | description                                   |
| :--------------------------: | :-------------------------------------------- |
|    `.nvp__sticky-footer`     | The wrapper around the content and the footer |
|  `.nvp__sticky-footer__bar`  | The `<footer>` element                        |
| `.nvp__sticky-footer__inner` | The row in the footer, with the max width     |
| `.nvp__sticky-footer__left`  | Container for the start of the footer         |
| `.nvp__sticky-footer__right` | Container for the end of the footer           |
