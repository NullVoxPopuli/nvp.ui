# Banner

A short message in a band across the middle of the window, for example "URL copied to clipboard".
Use it for a confirmation after a keyboard shortcut, where the user does not look at a button.
For a message that must not cover the page, use a [Toast](/Docs/8-feedback/toast).

You own the time. Set `@isShowing` to `true`, and back to `false` when the message must go away.
The banner fades in and out. The page under it still takes the clicks.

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

`@variant="success"` colors the edges green.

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

- The banner is a `status` live region, so a screen reader reads the message when it shows.
- The banner stays in the page while it is hidden, so that screen readers know the live region before the first message.
- While it is hidden, the message is `visibility: hidden` and is not in the accessibility tree.
- The banner takes no pointer events and no focus. Do not put buttons or links in it.
- A banner is not for errors: an error must stay until the user reads it. Use a `StatusBar` with `@variant="error"`.
- With reduced motion, the banner does not fade.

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
