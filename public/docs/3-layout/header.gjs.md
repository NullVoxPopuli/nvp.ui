# Header

A sticky header for the app.

## Auto positioning

By default (`@position="auto"`), the header sticks to the top, and moves to the bottom in narrow or tall containers, where thumbs can reach it.

Drag the resize handle in the bottom-right corner of the frame to see it move.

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

The header moves to the bottom when its container is:

- 480px wide or less, with `container-type: inline-size` or `size`
- at least as tall as it is wide, with `container-type: size`

Without a container, the header stays at the top. `<ApplicationShell>` is an `inline-size` container.

At the bottom, the header relies on `order` and `position: sticky`. Its parent must be a column flex or grid layout that fills the container, as `<ApplicationShell>` is.

## Explicit top

`@position="top"` always sticks to the top:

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

`@position="bottom"` always sticks to the bottom:

```gjs live preview no-shadow
import { Header } from "nvp.ui/header";

<template>
  <div class="scroll-container">
    <div class="scroll-content">
      <p>Scroll down — the footer navigation stays at the bottom.</p>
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

|       key       | description                                                |
| :-------------: | :--------------------------------------------------------- |
| `data-position` | the value of `@position`: `"auto"`, `"top"`, or `"bottom"` |

### Styling

Public selectors:

|          key          | description        |
| :-------------------: | :----------------- |
|    `.nvp__header`     | the header         |
| `.nvp__header__left`  | the `:left` block  |
| `.nvp__header__right` | the `:right` block |
