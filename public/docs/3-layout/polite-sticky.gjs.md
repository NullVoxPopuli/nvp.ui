# Polite Sticky

A modifier that slides a sticky header or footer out of view while the user scrolls away from it, and back when they reverse.

It treats a `<footer>` as a footer, and any other element as a header.

## Header

Scroll down in the box to hide the header, and up to show it.

```gjs live preview no-shadow
import { politeSticky } from "nvp.ui/polite-sticky";

<template>
  <div
    class="demo"
    style="height: 180px; overflow-y: scroll; position: relative;"
    tabindex="0"
    role="region"
    aria-label="Polite header demo"
  >

    <header {{politeSticky}}>
      Polite Header
    </header>

    <div class="content">
      <p>Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt
        ut labore et dolore magna aliqua.</p>
      <p>Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea
        commodo consequat.</p>
      <p>Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat
        nulla pariatur.</p>
      <p>Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit
        anim id est laborum.</p>
      <p>Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque
        laudantium, totam rem aperiam.</p>
      <p>Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia
        consequuntur magni dolores.</p>
    </div>
  </div>
  <style>
    @scope {
      .demo {
        border: 1px solid var(--border-color);
        border-radius: var(--radius);
      }
      header {
        padding: 0.75rem 1rem;
        font-weight: 600;
        background: var(--header-background);
        filter: var(--shadow-xl);
        z-index: 1;
      }
      .content {
        padding: 1rem;
      }
    }
  </style>
</template>
```

### With the Header component

```gjs live preview no-shadow
import { Header } from "nvp.ui/header";
import { politeSticky } from "nvp.ui/polite-sticky";

<template>
  <div
    class="demo"
    style="height: 180px; overflow-y: scroll; position: relative;"
    tabindex="0"
    role="region"
    aria-label="Polite Header component demo"
  >

    <Header {{politeSticky}}>
      <:left>My App</:left>
      <:right>Menu</:right>
    </Header>

    <div class="content">
      <p>Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt
        ut labore et dolore magna aliqua.</p>
      <p>Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea
        commodo consequat.</p>
      <p>Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat
        nulla pariatur.</p>
      <p>Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit
        anim id est laborum.</p>
      <p>Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque
        laudantium, totam rem aperiam.</p>
      <p>Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia
        consequuntur magni dolores.</p>
    </div>
  </div>
  <style>
    @scope {
      .demo {
        border: 1px solid var(--border-color);
        border-radius: var(--radius);
      }
      .content {
        padding: 1rem;
      }
    }
  </style>
</template>
```

## Footer

Scroll up in the box to hide the footer, and down to show it.

```gjs live preview no-shadow
import { politeSticky } from "nvp.ui/polite-sticky";

<template>
  <div
    class="demo"
    style="height: 180px; overflow-y: scroll; position: relative;"
    tabindex="0"
    role="region"
    aria-label="Polite footer demo"
  >
    <div class="content">
      <p>Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt
        ut labore et dolore magna aliqua.</p>
      <p>Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea
        commodo consequat.</p>
      <p>Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat
        nulla pariatur.</p>
      <p>Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit
        anim id est laborum.</p>
      <p>Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque
        laudantium, totam rem aperiam.</p>
      <p>Nemo enim ipsam voluptatem quia voluptas sit aspernatur aut odit aut fugit, sed quia
        consequuntur magni dolores.</p>
    </div>

    <footer {{politeSticky}}>
      Polite Footer
    </footer>

  </div>
  <style>
    @scope {
      .demo {
        border: 1px solid var(--border-color);
        border-radius: var(--radius);
      }
      footer {
        padding: 0.75rem 1rem;
        font-weight: 600;
        background: var(--header-background);
        filter: var(--shadow-xl);
        z-index: 1;
      }
      .content {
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

### CSS Classes

|         class          | description                     |
| :--------------------: | :------------------------------ |
|     `.nvp__polite`     | every element with the modifier |
| `.nvp__polite__header` | a header                        |
| `.nvp__polite__footer` | a footer                        |

### CSS Custom Properties

|     property      | description                                                   |
| :---------------: | :------------------------------------------------------------ |
| `--polite-offset` | how far the element has moved, in pixels. Set by the modifier |
