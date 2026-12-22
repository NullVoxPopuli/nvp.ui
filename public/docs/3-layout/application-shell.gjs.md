# ApplicationShell

A full-page layout with a [`Header`](/Docs/3-layout/header), a sidebar, and a mobile menu.

It needs a parent with a height, such as `100dvh`.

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

| Block          | Description                                                           |
| :------------- | :-------------------------------------------------------------------- |
| `:headerLeft`  | the left side of the header, after the menu toggle                    |
| `:headerRight` | the right side of the header                                          |
| `:nav`         | the navigation. Renders twice: in the sidebar, and in the mobile menu |
| `:default`     | the main content                                                      |

A click in the mobile menu closes it.

The shell also keeps a `theme-light` or `theme-dark` class on `<body>`, in sync with the [ThemeToggle](/Docs/6-actions/theme-toggle).

## Swipe to open

On touch screens, a swipe to the right that starts in the first 24px of the shell opens the mobile menu.
24px is the side padding of the content, so the swipe does not conflict with code blocks or sliders.

In iOS Safari, the outer 15px of the screen belongs to the browser's back gesture.

## Scroll position

The content pane scrolls, not the document.
To reset and restore its scroll position on navigation, see [Scroll position](/Docs/5-navigation/scroll-position).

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

| Class                              | Description                             |
| :--------------------------------- | :-------------------------------------- |
| `.nvp__application-shell__layout`  | the grid of the sidebar and the content |
| `.nvp__application-shell__sidebar` | the sidebar                             |
| `.nvp__application-shell__content` | the `<main>` element                    |

### Responsive behavior

The layout uses container queries, so it responds to the width of the shell, not of the viewport.

| Container width | Sidebar | Hamburger toggle              |
| :-------------- | :------ | :---------------------------- |
| `≥ 768px`       | Visible | Hidden                        |
| `< 768px`       | Hidden  | Visible (opens mobile drawer) |
