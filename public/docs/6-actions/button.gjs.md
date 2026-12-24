# Button

The accessible button is an improvement on the native `<button>` by providing additional information when disabled, tooltips, etc

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ExternalLink } from "nvp.ui/external-link";

const Reasoning = <template>
  You are missing the following permissions:

  <ul>
    <li>blogs.read</li>
    <li>blogs.write</li>
  </ul>

  To gain these permissions, consider purchasing a
  <ExternalLink href="https://example.com">
    Blogging Subscription
  </ExternalLink>
</template>;

<template>
  <Button>Default</Button>
  <Button @variant="primary">Primary</Button>
  <Button @variant="secondary">Secondary</Button>
  <Button @variant="danger">Danger</Button>
  <Button @variant="bare">Bare</Button>

  <br /><br />

  <Button>
    <:start>✨</:start>
    <:text>text with icons</:text>
    <:end>🎉</:end>
  </Button>
  <Button @start="✨">
    Button text
  </Button>
  <Button @end="✨">
    Button text
  </Button>

  <br /><br />
  <Button @variant="primary" @disabled="Disabled for visual Demo">Primary</Button>
  <Button @variant="secondary" @disabled="Disabled for visual Demo">Secondary</Button>
  <Button @variant="danger" @disabled="Disabled for visual Demo">Danger</Button>

  <br /><br />
  <Button @variant="primary" @disabled={{Reasoning}}>Create Blog Post</Button>
  <Button @variant="primary">Create Blog Post</Button>
</template>
```

## Tooltips

A button with only an icon doesn't say what it does, so `@tooltip` shows a short hint on hover and on keyboard focus. If there is a keyboard shortcut, put that in the tooltip as well, so that people can find it.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import Flip from "@material-symbols/svg-600/outlined/flip.svg";
import Redo from "@material-symbols/svg-600/outlined/redo.svg";
import Undo from "@material-symbols/svg-600/outlined/undo.svg";

const Hint = <template>
  Undo the last change (<kbd>Ctrl</kbd> + <kbd>Z</kbd>)
</template>;

<template>
  <Button aria-label="Mirror" @tooltip="Mirror the video (H)"><Flip
      width="1em"
      height="1em"
      fill="currentColor"
      aria-hidden="true"
    /></Button>
  <Button aria-label="Undo" @tooltip={{Hint}}><Undo
      width="1em"
      height="1em"
      fill="currentColor"
      aria-hidden="true"
    /></Button>
  <Button aria-label="Redo" @tooltip="Redo" @disabled="Nothing to redo"><Redo
      width="1em"
      height="1em"
      fill="currentColor"
      aria-hidden="true"
    /></Button>
</template>
```

If `@disabled` is set, the disabled reason is shown _instead of_ the tooltip. The `@tooltip` isn't rendered at all, so neither sighted users nor screen readers get it until the button is enabled again. In the demo above, the Redo button shows "Nothing to redo", rather than "Redo".

On hover, there is a 300ms wait before the tooltip shows, so that moving the pointer across a row of buttons doesn't open all their tooltips. You can change this with `--tooltip-delay`. On keyboard focus, there is no wait.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The button is always focusable with both mouse and keyboard
- Usage of the `disabled` attribute is forbidden, as a button should explain _why_ it is disabled and ideally provided a call to action if the user can do something about that disabled state
- screen-reader users will be able to read the disabled reason's text after the contents of the button
  - sighted users have visual indication that a button may be disabled and hovering / focusing will reveal the reason
  - the disabled reason tooltip is focusable so that both mouse and keyboard users can interact with the tooltip
- `@tooltip` is the description of the button (`aria-describedby`), and not part of its name, so an icon-only button still needs an `aria-label`
  - the tooltip shows on hover and on keyboard focus, and stays while the pointer is on it
  - if `@disabled` is set, the disabled reason is shown, and the `@tooltip` isn't rendered
  - <kbd>Escape</kbd> hides the tooltip until the pointer or the focus leaves the button ([WCAG 1.4.13](https://www.w3.org/WAI/WCAG22/Understanding/content-on-hover-or-focus.html))

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/button" @name="Signature" />
</template>
```

### State Attributes

none

### Styling

Public selectors:

|               key               | description                             |
| :-----------------------------: | :-------------------------------------- |
| `.nvp__button__disabled-reason` | the tooltip with the `@disabled` reason |
|     `.nvp__button__tooltip`     | the tooltip with the `@tooltip` hint    |

CSS variables:

|        key        | description                                                                                |
| :---------------: | :----------------------------------------------------------------------------------------- |
| `--tooltip-delay` | how long the pointer must stay on the button before the `@tooltip` shows (default `300ms`) |
