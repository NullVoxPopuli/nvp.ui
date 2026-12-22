# Button

A `<button>` with variants, tooltips, and a disabled state that explains itself.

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

`@tooltip` shows a hint on hover and keyboard focus. Use it to explain an icon-only button, or to show a shortcut.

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

While `@disabled` is set, its reason replaces the tooltip. In the demo, the Redo button shows "Nothing to redo".

On hover, the tooltip appears after `--tooltip-delay`. On keyboard focus, it appears immediately.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- `@disabled` sets `aria-disabled`, not `disabled`, so the button stays focusable and people can read the reason.
- The reason comes after the button's content for screen readers. Its tooltip is focusable, so it can contain a link.
- `@tooltip` is the description of the button (`aria-describedby`), not its name. An icon-only button still needs an `aria-label`.
- <kbd>Escape</kbd> hides the tooltip until the pointer or focus leaves the button ([WCAG 1.4.13](https://www.w3.org/WAI/WCAG22/Understanding/content-on-hover-or-focus.html)).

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

|               key               | description             |
| :-----------------------------: | :---------------------- |
| `.nvp__button__disabled-reason` | the `@disabled` tooltip |
|     `.nvp__button__tooltip`     | the `@tooltip` tooltip  |

CSS variables:

|        key        | description                                                    |
| :---------------: | :------------------------------------------------------------- |
| `--tooltip-delay` | the delay before `@tooltip` appears on hover (default `300ms`) |
