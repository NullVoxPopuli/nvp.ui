# ButtonGroup

`ButtonGroup` joins buttons into one shape: the buttons share their borders, and only the outer corners are round.
To put groups in a row with a line between them, use a [Toolbar](/Docs/6-actions/toolbar).

```gjs live preview no-shadow
import { ButtonGroup } from "nvp.ui/button-group";
import { ToggleButton } from "nvp.ui/toggle-button";
import { tracked } from "@glimmer/tracking";

const bold = tracked(true);
const italic = tracked(false);
const underline = tracked(false);

const toggle = (state) => () => (state.value = !state.value);

<template>
  <ButtonGroup aria-label="Text style">
    <ToggleButton aria-label="Bold" @pressed={{bold.value}} @onClick={{toggle bold}}>
      <b aria-hidden="true">B</b>
    </ToggleButton>
    <ToggleButton aria-label="Italic" @pressed={{italic.value}} @onClick={{toggle italic}}>
      <i aria-hidden="true">I</i>
    </ToggleButton>
    <ToggleButton aria-label="Underline" @pressed={{underline.value}} @onClick={{toggle underline}}>
      <u aria-hidden="true">U</u>
    </ToggleButton>
  </ButtonGroup>
</template>
```

## Segmented buttons

A `ButtonGroup` alone, without a `Toolbar`, is a row of joined buttons.
Each button stays a tab stop of its own.
With `ToggleButton`s, the pressed button shows which option is on.

```gjs live preview no-shadow
import { ButtonGroup } from "nvp.ui/button-group";
import { ToggleButton } from "nvp.ui/toggle-button";
import { tracked } from "@glimmer/tracking";

const view = tracked("week");
const show = (value) => () => (view.value = value);

<template>
  <ButtonGroup aria-label="Calendar view">
    <ToggleButton @pressed={{eq view.value "day"}} @onClick={{show "day"}}>Day</ToggleButton>
    <ToggleButton @pressed={{eq view.value "week"}} @onClick={{show "week"}}>Week</ToggleButton>
    <ToggleButton @pressed={{eq view.value "month"}} @onClick={{show "month"}}>Month</ToggleButton>
  </ButtonGroup>

  <p>Showing the {{view.value}}.</p>
</template>
```

## Variants

All the `@variant`s of Button work in a group.
Members of a group can have different variants.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ButtonGroup } from "nvp.ui/button-group";

<template>
  <div style="display: grid; gap: 1rem; justify-items: start;">
    <ButtonGroup aria-label="Default">
      <Button>One</Button><Button>Two</Button><Button>Three</Button>
    </ButtonGroup>
    <ButtonGroup aria-label="Primary">
      <Button @variant="primary">One</Button>
      <Button @variant="primary">Two</Button>
      <Button @variant="primary">Three</Button>
    </ButtonGroup>
    <ButtonGroup aria-label="Secondary">
      <Button @variant="secondary">One</Button>
      <Button @variant="secondary">Two</Button>
      <Button @variant="secondary">Three</Button>
    </ButtonGroup>
    <ButtonGroup aria-label="Danger">
      <Button @variant="danger">One</Button>
      <Button @variant="danger">Two</Button>
      <Button @variant="danger">Three</Button>
    </ButtonGroup>
    <ButtonGroup aria-label="Bare">
      <Button @variant="bare">One</Button>
      <Button @variant="bare">Two</Button>
      <Button @variant="bare">Three</Button>
    </ButtonGroup>
    <ButtonGroup aria-label="Save">
      <Button @variant="primary">Save</Button>
      <Button>Save as</Button>
      <Button @variant="danger">Discard</Button>
    </ButtonGroup>
  </div>
</template>
```

## Disabled buttons

A disabled member keeps its place in the group.
Like every Button, it stays focusable and tells why it is disabled.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ButtonGroup } from "nvp.ui/button-group";
import Redo from "@material-symbols/svg-600/outlined/redo.svg";
import Undo from "@material-symbols/svg-600/outlined/undo.svg";

<template>
  <ButtonGroup aria-label="History">
    <Button aria-label="Undo" @tooltip="Undo"><Undo
        width="1em"
        height="1em"
        fill="currentColor"
        aria-hidden="true"
      /></Button>
    <Button aria-label="Redo" @disabled="Nothing to redo"><Redo
        width="1em"
        height="1em"
        fill="currentColor"
        aria-hidden="true"
      /></Button>
    <Button @disabled="The history is empty">Show history</Button>
  </ButtonGroup>
</template>
```

## Vertical

Set `@orientation="vertical"` to join the buttons from top to bottom.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ButtonGroup } from "nvp.ui/button-group";

<template>
  <ButtonGroup @orientation="vertical" aria-label="Zoom">
    <Button aria-label="Zoom in">+</Button>
    <Button aria-label="Zoom out">−</Button>
  </ButtonGroup>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- `ButtonGroup` has `role="group"`. Give it a name with `aria-label` or `aria-labelledby`.
- A button that shows only an icon needs `aria-label`. Put `aria-hidden="true"` on the icon, and add a `@tooltip` for sighted users.
- A `ToggleButton` says "pressed" or "not pressed" to screen readers, and looks pushed in when it is pressed.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/button-group"
    @name="Signature"
  />
</template>
```

### Styling

| CSS variable                   | description                         |
| :----------------------------- | :---------------------------------- |
| `--button-group-divider-color` | the line between two `bare` members |

The group changes the corners and borders of its direct `<button>` and `<a>` children.
A Menu trigger is a `<button>`, so a Menu can be a member too.
