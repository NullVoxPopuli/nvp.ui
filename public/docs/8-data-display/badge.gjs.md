# Badge

A short label for a status, a count, or a tag. It can have icons, as well as a button on its side.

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

`<:start>` is for an icon before the text, and `<:end>` is for an icon after the text.
There are also `@start` and `@end` args, for when all you need is a string, like an emoji.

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

The `<:button>` block yields a `Button` that fits the badge, and takes the same args as [Button](/Docs/6-actions/button), such as `@onClick` and `@tooltip`. If the button only has an icon, it needs an `aria-label`.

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

- The badge is plain text in a `<span>`, so screen readers read it along with the text around it.
- Icons have `aria-hidden="true"`. If an icon means something, put that meaning in the text too.
- The side button is a real `<button>`. Give it an `aria-label` if it only has an icon.
- If the button removes its badge, the focus goes away with it, so you'll want to move the focus to something nearby.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/badge" @name="BadgeSignature" />
</template>
```

### State Attributes

|   attribute    | values                                   | description           |
| :------------: | :--------------------------------------- | :-------------------- |
| `data-variant` | `primary`, `secondary`, `danger`, absent | Controls badge colors |

### Styling

Public selectors:

|          key          | description                    |
| :-------------------: | :----------------------------- |
|     `.nvp__badge`     | Root badge element             |
|  `.nvp__badge__text`  | The badge text                 |
| `.nvp__badge__start`  | Content before the text        |
|  `.nvp__badge__end`   | Content after the text         |
| `.nvp__badge__button` | Wrapper around the side button |

CSS variables:

|           key            | description                                    |
| :----------------------: | :--------------------------------------------- |
|     `--badge-color`      | The color of the background and the edge       |
| `--badge-background-mix` | How much of `--badge-color` the background has |
|   `--badge-font-size`    | The text size, `0.875em` by default            |
|     `--badge-radius`     | The corner radius                              |
