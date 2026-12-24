# Banner

A short message in a band across the middle of the window, such as "URL copied to clipboard".
This is useful for confirming that a keyboard shortcut worked, because the user isn't looking at a button. If the message shouldn't cover the page, use a [Toast](/Docs/9-feedback/toast).

You control the timing, by setting `@isShowing` to `true`, and then back to `false` when the message should go away. The banner fades in and out, and the page under it can still be clicked.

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

- The banner is a `status` live region, so screen readers read the message when it shows.
- The banner is always on the page, even while hidden, so that screen readers know about the live region before the first message.
- While it's hidden, the message is `visibility: hidden`, and not in the accessibility tree.
- The banner doesn't receive pointer events or focus, so don't put buttons or links in it.
- Don't use a banner for errors, because errors need to stay until the user has read them. Use a `StatusBar` with `@variant="error"` instead.
- With reduced motion, the banner doesn't fade.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/banner" @name="Signature" />
</template>
```

### State Attributes

|       key        | description                          |
| :--------------: | :----------------------------------- |
| `[data-showing]` | present while the message shows      |
| `[data-variant]` | the variant: `"info"` or `"success"` |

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
