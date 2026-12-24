# ApplicationShell

The layout for a whole app: a sticky header, a sidebar that turns into a mobile menu on small screens, and a main content area, with theming already hooked up.

Internally, this uses [`Shell`](/Docs/6-actions/theme-toggle) (theme sync), [`Header`](/Docs/3-layout/header), and [ember-mobile-menu](https://github.com/nickschot/ember-mobile-menu) for the push-style mobile menu.

```gjs live preview no-shadow
import { ApplicationShell } from "nvp.ui/application-shell";

<template>
  <div class="demo-container">
    <ApplicationShell>
      <:headerLeft>
        <a href="/">My App</a>
      </:headerLeft>
      <:headerRight>
        <a href="/about">About</a>
        <a href="/docs">Docs</a>
      </:headerRight>
      <:nav>
        <nav>
          <ul>
            <li><a href="/">Home</a></li>
            <li><a href="/getting-started">Getting Started</a></li>
            <li><a href="/components">Components</a></li>
            <li><a href="/guides">Guides</a></li>
          </ul>
        </nav>
      </:nav>
      <:default>
        <p>Main content goes here. The sidebar is visible on desktop and collapses into a hamburger
          menu on mobile.</p>
        <p>Drag the resize handle on the right edge below 768px to see the hamburger menu appear.</p>
      </:default>
    </ApplicationShell>
  </div>

  <style>
    @scope {
      .demo-container {
        height: 20rem;
        width: 100%;
        min-width: 20rem;
        overflow: auto;
        resize: horizontal;
        border: 1px solid light-dark(rgba(0, 0, 0, 0.15), rgba(255, 255, 255, 0.1));
        border-radius: 0.5rem;
      }
    }
  </style>
</template>
```

## Named Blocks

There are four named blocks:

| Block          | Description                                                                    |
| :------------- | :----------------------------------------------------------------------------- |
| `:headerLeft`  | Left side of the header, after the hamburger toggle                            |
| `:headerRight` | Right side of the header, usually for links, the theme toggle, etc             |
| `:nav`         | Sidebar navigation, rendered in both the desktop sidebar and the mobile drawer |
| `:default`     | Main content area                                                              |

## What's included

You don't need to set up any of these yourself:

- Theme syncing: `Shell` reads the user's color scheme preference and syncs the `theme-light` / `theme-dark` classes on `<body>`
- The sticky header: the `:left` and `:right` blocks of `Header` are wired to `:headerLeft` and `:headerRight`
- The mobile menu: a push-style drawer that shows the `:nav` content on small screens, and closes when a nav item is tapped
- The hamburger toggle, which is only in the header below 768px
- A CSS grid for the sidebar and main content, where the sidebar hides below 768px (that's when the mobile menu takes over)

## Swipe to open

On touch screens, swiping right from the left edge opens the mobile menu.
The swipe has to start in the first 24px of the shell, which is the side padding of the content, so there's never any content under it.

A wider zone would be easier to hit, but it'd reach into the content, and then swiping a code block or range slider near the left edge would open the menu instead of scrolling the code or moving the slider.

In iOS Safari, swipes that start in the outer 15px of the screen belong to the browser's back gesture.

## Scroll position

The content pane is what scrolls, not the document.
To start each page at the top, and to restore the position when going back, see [Scroll position](/Docs/5-navigation/scroll-position).

## Minimal example

```gjs
import { ApplicationShell } from "nvp.ui/application-shell";

<template>
  <ApplicationShell>
    <:headerLeft>
      <a href="/">Home</a>
    </:headerLeft>
    <:nav>
      <nav>
        <ul>
          <li><a href="/page-1">Page 1</a></li>
          <li><a href="/page-2">Page 2</a></li>
        </ul>
      </nav>
    </:nav>
    <:default>
      {{outlet}}
    </:default>
  </ApplicationShell>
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
  <ComponentSignature
    @package="."
    @module="declarations/components/application-shell"
    @name="ApplicationShellSignature"
  />
</template>
```

### CSS Classes

| Class                                | Description                              |
| :----------------------------------- | :--------------------------------------- |
| `.nvp__application-shell__layout`    | The sidebar + main grid container        |
| `.nvp__application-shell__sidebar`   | The sidebar wrapper (hidden below 768px) |
| `.nvp__application-shell__content`   | The main content area                    |
| `.nvp__application-shell__menu-icon` | The hamburger menu SVG icon              |

### Responsive behavior

This uses container queries, so what matters is the width of the container, rather than the width of the viewport.

| Container width | Sidebar | Hamburger toggle              |
| :-------------- | :------ | :---------------------------- |
| `≥ 768px`       | Visible | Hidden                        |
| `< 768px`       | Hidden  | Visible (opens mobile drawer) |
