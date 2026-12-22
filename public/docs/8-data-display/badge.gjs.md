# Badge

A short label for a status, a count, or a tag, with optional icons and a button.

```gjs live preview no-shadow
import { Badge } from "nvp.ui/badge";

<template>
  <Badge>Default</Badge>
  <Badge @variant="primary">Primary</Badge>
  <Badge @variant="secondary">Secondary</Badge>
  <Badge @variant="danger">Danger</Badge>
</template>
```

## Icons

Put icons in the `<:start>` and `<:end>` blocks. For text or an emoji, use `@start` and `@end`.

```gjs live preview no-shadow
import { Badge } from "nvp.ui/badge";

import Check from "@material-symbols/svg-600/outlined/check.svg";
import Code from "@material-symbols/svg-600/outlined/code.svg";
import Person from "@material-symbols/svg-600/outlined/person-fill.svg";

<template>
  <Badge @variant="primary">
    <:start><Check width="1em" height="1em" fill="currentColor" aria-hidden="true" /></:start>
    <:default>Passing</:default>
  </Badge>

  <Badge>
    <:start><Person width="1em" height="1em" fill="currentColor" aria-hidden="true" /></:start>
    <:default>3 reviewers</:default>
  </Badge>

  <Badge @variant="secondary">
    <:default>TypeScript</:default>
    <:end><Code width="1em" height="1em" fill="currentColor" aria-hidden="true" /></:end>
  </Badge>

  <Badge @start="✨">New</Badge>
</template>
```

## Button

The `<:button>` block yields a `Button` sized for the badge, with the same arguments as [Button](/Docs/6-actions/button).

```gjs live preview no-shadow
import { trackedArray } from "@ember/reactive/collections";

import { Badge } from "nvp.ui/badge";
import { Button } from "nvp.ui/button";

import Close from "@material-symbols/svg-600/outlined/close.svg";

<template>
  {{#each tags as |tag|}}
    <Badge @variant="primary">
      <:default>{{tag}}</:default>
      <:button as |SideButton|>
        <SideButton aria-label="Remove {{tag}}" @tooltip="Remove" @onClick={{fn remove tag}}>
          <Close width="1em" height="1em" fill="currentColor" aria-hidden="true" />
        </SideButton>
      </:button>
    </Badge>
  {{else}}
    <Button @onClick={{reset}}>Bring the tags back</Button>
  {{/each}}
</template>

const ALL = ["ember", "glimmer", "vite"];
const tags = trackedArray(ALL.slice());

function remove(tag) {
  tags.splice(tags.indexOf(tag), 1);
}

function reset() {
  for (const tag of ALL) tags.push(tag);
}
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The badge is a `<span>`, and screen readers read it as part of the text around it.
- Icons in a badge need `aria-hidden="true"`. If an icon has a meaning, put it in the text too.
- An icon-only button needs an `aria-label`.
- If the button removes the badge, move focus to a related element.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/badge" @name="BadgeSignature" />
</template>
```

### State Attributes

|   attribute    | values                                   | description             |
| :------------: | :--------------------------------------- | :---------------------- |
| `data-variant` | `primary`, `secondary`, `danger`, absent | the value of `@variant` |

### Styling

Public selectors:

|          key          | description                   |
| :-------------------: | :---------------------------- |
|     `.nvp__badge`     | the badge                     |
|  `.nvp__badge__text`  | the text                      |
| `.nvp__badge__start`  | the content before the text   |
|  `.nvp__badge__end`   | the content after the text    |
| `.nvp__badge__button` | the wrapper around the button |

CSS variables:

|           key            | description                                    |
| :----------------------: | :--------------------------------------------- |
|     `--badge-color`      | the color of the background and the border     |
| `--badge-background-mix` | the share of `--badge-color` in the background |
|   `--badge-font-size`    | the font size (default `0.875em`)              |
|     `--badge-radius`     | the corner radius                              |
