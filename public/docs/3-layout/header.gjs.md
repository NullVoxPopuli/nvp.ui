# Header

The `<Header />` component provides a navigation bar for your application. By
default (`@position="auto"`) it sticks to the top, but moves to the bottom
of tall or narrow containers, where thumbs can reach it. You can also pick a
side with `@position="top"` or `@position="bottom"`.

## Auto positioning

Drag the resize handle in the bottom-right corner of the frame. When the frame
is narrow, or taller than it is wide, the header moves to the bottom, and when
it's wide again, the header goes back to the top.

```gjs live preview no-shadow
import { Header } from "nvp.ui/header";

<template>
  <div class="resizable-app">
    <Header>
      <:left>
        <strong>my-app</strong>
      </:left>
      <:right>
        <a href="#home">Home</a>
        <a href="#about">About</a>
      </:right>
    </Header>

    <div class="fake-content">
      <p>This frame is a
        <code>container-type: size</code>
        element, so the header can query both its width ("narrow") and its aspect ratio ("tall").</p>
      <p>Resize me &#x2198;</p>
    </div>
  </div>

  <style>
    @scope {
      .resizable-app {
        /* the header queries this element */
        container-type: size;

        /* let the header re-order itself to the bottom edge */
        display: flex;
        flex-direction: column;

        resize: both;
        overflow: auto;
        width: min(36rem, 100%);
        height: 18rem;
        min-width: 13rem;
        min-height: 11rem;
        max-width: 100%;
        max-height: 38rem;
        border: 1px solid light-dark(rgba(0, 0, 0, 0.15), rgba(255, 255, 255, 0.1));
        border-radius: 0.5rem;
      }
      .fake-content {
        flex: 1;
        padding: 1rem;
      }
      .fake-content p {
        margin: 0 0 1rem;
        color: light-dark(#666, #aaa);
      }
    }
  </style>
</template>
```

How "auto" works is that there are two container queries, narrow
(`(max-width: 480px)`) and tall (`(max-aspect-ratio: 1/1)`):

- narrow works inside any container, including the `inline-size` wrapper of
  `<ApplicationShell>`. This docs site uses it, so the header here is at the
  bottom on phones
- tall also applies inside `container-type: size` elements, like the demo frame
  above, or the layout root of this site, so if you make this window portrait-ish,
  the header here moves to the bottom as well. It has to be a separate query
  because aspect-ratio needs size containment, so a combined `or` query would
  skip `inline-size` containers entirely, and narrow would stop working in the
  shell
- without any container ancestor, `@container` rules never match (they don't
  fall back to the viewport), so "auto" stays at the top. To opt in, add a
  `container-type` to your layout root

At the bottom, the header uses `position: sticky` and flex `order`, so its
parent should be a column flex (or grid) layout that fills the container. The
content pane of `<ApplicationShell>` already is one, and the demo above shows the
minimum you'd need without it.

## Explicit top

`@position="top"` always sticks to the top, no matter the container:

```gjs live preview no-shadow
import { Header } from "nvp.ui/header";

<template>
  <div class="scroll-container">
    <Header @position="top">
      <:left>
        <a href="/">nvp.ui</a>
      </:left>
      <:right>
        <a href="/about">About</a>
        <a href="/contact">Contact</a>
      </:right>
    </Header>

    <div class="scroll-content">
      <p>Scroll down to see the header stick to the top.</p>
      <p>Lorem ipsum dolor sit amet, consectetur adipiscing elit.</p>
      <p>Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.</p>
      <p>Ut enim ad minim veniam, quis nostrud exercitation ullamco.</p>
      <p>Duis aute irure dolor in reprehenderit in voluptate velit.</p>
      <p>Excepteur sint occaecat cupidatat non proident.</p>
    </div>
  </div>

  <style>
    @scope {
      .scroll-container {
        height: 12rem;
        overflow-y: auto;
        border: 1px solid light-dark(rgba(0, 0, 0, 0.15), rgba(255, 255, 255, 0.1));
        border-radius: 0.5rem;
      }
      .scroll-content {
        padding: 1rem;
      }
      .scroll-content p {
        margin: 1.5rem 0;
        color: light-dark(#666, #aaa);
      }
    }
  </style>
</template>
```

## Explicit bottom

`@position="bottom"` always sticks to the bottom. Scroll this container to see
it stay there:

```gjs live preview no-shadow
import { Header } from "nvp.ui/header";

<template>
  <div class="scroll-container">
    <div class="scroll-content">
      <p>Scroll down, and the footer navigation stays at the bottom.</p>
      <p>Lorem ipsum dolor sit amet, consectetur adipiscing elit.</p>
      <p>Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.</p>
      <p>Ut enim ad minim veniam, quis nostrud exercitation ullamco.</p>
      <p>Duis aute irure dolor in reprehenderit in voluptate velit.</p>
      <p>Excepteur sint occaecat cupidatat non proident.</p>
    </div>

    <Header @position="bottom">
      <:left>
        <span>Footer Navigation</span>
      </:left>
      <:right>
        <a href="/about">About</a>
        <a href="/contact">Contact</a>
      </:right>
    </Header>
  </div>

  <style>
    @scope {
      .scroll-container {
        height: 12rem;
        overflow-y: auto;
        border: 1px solid light-dark(rgba(0, 0, 0, 0.15), rgba(255, 255, 255, 0.1));
        border-radius: 0.5rem;
      }
      .scroll-content {
        padding: 1rem;
      }
      .scroll-content p {
        margin: 1.5rem 0;
        color: light-dark(#666, #aaa);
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

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/header" @name="Signature" />
</template>
```

### State Attributes

|       key       | description                                                              |
| :-------------: | :----------------------------------------------------------------------- |
| `data-position` | The authored `@position`: `"auto"` (the default), `"top"`, or `"bottom"` |

### Styling

Public selectors:

|          key          | description                         |
| :-------------------: | :---------------------------------- |
|    `.nvp__header`     | The header element                  |
| `.nvp__header__left`  | Container for left-aligned content  |
| `.nvp__header__right` | Container for right-aligned content |

The header uses `position: sticky` with:

- `top: 0` for `@position="top"` (and `"auto"` on wide containers)
- `bottom: 0` for `@position="bottom"` (and `"auto"` on narrow / tall
  containers), as well as flex `order: 1` for `"auto"`, so that column layouts place it last
- a shadow that goes upward when the header is at the bottom
