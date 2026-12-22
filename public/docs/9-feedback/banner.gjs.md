# Banner

A short message in a band across the window, for example "URL copied to clipboard".
Use it to confirm a keyboard shortcut, when the user is not looking at a button. If the message must not cover the page, use a [Toast](/Docs/9-feedback/toast).

You control when it is visible, with `@isShowing`. It does not hide by itself.

```gjs live preview no-shadow
import { Banner } from "nvp.ui/banner";
import { Button } from "nvp.ui/button";
import { tracked } from "@glimmer/tracking";

const copied = tracked(false);
let timer;

const copy = () => {
  copied.value = true;
  clearTimeout(timer);
  timer = setTimeout(() => (copied.value = false), 2000);
};

<template>
  <Button @onClick={{copy}}>Copy the URL</Button>

  <Banner @isShowing={{copied.value}}>URL copied to clipboard</Banner>
</template>
```

## Variants

`@variant="success"` makes the edges green.

```gjs live preview no-shadow
import { Banner } from "nvp.ui/banner";
import { Button } from "nvp.ui/button";
import { tracked } from "@glimmer/tracking";

const saved = tracked(false);
let timer;

const save = () => {
  saved.value = true;
  clearTimeout(timer);
  timer = setTimeout(() => (saved.value = false), 2000);
};

<template>
  <Button @onClick={{save}}>Save</Button>

  <Banner @variant="success" @isShowing={{saved.value}}>Saved</Banner>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The banner is a `role="status"` live region, and stays in the DOM while hidden, so that screen readers announce the message.
- It does not take focus or pointer events. Do not put buttons or links in it.
- Do not use it for errors, which must stay until the user reads them. Use a [StatusBar](/Docs/9-feedback/status-bar) with `@variant="error"`.
- With reduced motion, it does not fade.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/banner" @name="Signature" />
</template>
```

### State Attributes

|       key        | description                         |
| :--------------: | :---------------------------------- |
| `[data-showing]` | present while the banner is visible |
| `[data-variant]` | `"info"` or `"success"`             |

### Styling

| CSS variable             | default                          |
| :----------------------- | :------------------------------- |
| `--banner-color`         | `--color-primary`, per variant   |
| `--banner-background`    | `--color-page-background` at 60% |
| `--banner-blur`          | `12px`                           |
| `--banner-padding`       | `2.5rem`                         |
| `--banner-font-size`     | `1.5rem`                         |
| `--banner-top`           | `40%`, the middle of the band    |
| `--banner-fade-duration` | `0.3s`, `0s` with reduced motion |
