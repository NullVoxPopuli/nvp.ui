# ButtonGroup and Toolbar

`ButtonGroup` joins buttons into one shape: the buttons share their borders, and only the outer corners are round.
`Toolbar` puts groups in a row with a line between them, and makes the row one tab stop.

```gjs live preview no-shadow
import { Button, ButtonGroup, Menu, ToggleButton, Toolbar } from "nvp.ui";
import { cell } from "ember-resources";

const bold = cell(true);
const italic = cell(false);
const underline = cell(false);
const align = cell("left");

const toggle = (state) => () => (state.current = !state.current);
const alignTo = (value) => () => (align.current = value);
const is = (a, b) => a === b;
const noop = () => {};

const AlignIcon = <template>
  <svg
    aria-hidden="true"
    width="16"
    height="16"
    viewBox="0 0 16 16"
    fill="currentColor"
    style="vertical-align: -0.125em"
  >
    <rect x="1" y="2" width="14" height="2" rx="1" />
    {{#if (is @to "left")}}
      <rect x="1" y="7" width="9" height="2" rx="1" />
      <rect x="1" y="12" width="11" height="2" rx="1" />
    {{else if (is @to "center")}}
      <rect x="3.5" y="7" width="9" height="2" rx="1" />
      <rect x="2.5" y="12" width="11" height="2" rx="1" />
    {{else}}
      <rect x="6" y="7" width="9" height="2" rx="1" />
      <rect x="4" y="12" width="11" height="2" rx="1" />
    {{/if}}
  </svg>
</template>;

const LinkIcon = <template>
  <svg
    aria-hidden="true"
    width="16"
    height="16"
    viewBox="0 0 16 16"
    fill="none"
    stroke="currentColor"
    stroke-width="1.75"
    stroke-linecap="round"
    style="vertical-align: -0.125em"
  >
    <path d="M6.5 9.5l3-3" />
    <path d="M7 4.5l1-1a2.83 2.83 0 0 1 4 4l-1 1" />
    <path d="M9 11.5l-1 1a2.83 2.83 0 0 1-4-4l1-1" />
  </svg>
</template>;

<template>
  <Toolbar aria-label="Text formatting">
    <ButtonGroup aria-label="Style">
      <ToggleButton aria-label="Bold" @pressed={{bold.current}} @onClick={{toggle bold}}>
        <b aria-hidden="true">B</b>
      </ToggleButton>
      <ToggleButton aria-label="Italic" @pressed={{italic.current}} @onClick={{toggle italic}}>
        <i aria-hidden="true">I</i>
      </ToggleButton>
      <ToggleButton
        aria-label="Underline"
        @pressed={{underline.current}}
        @onClick={{toggle underline}}
      >
        <u aria-hidden="true">U</u>
      </ToggleButton>
    </ButtonGroup>

    <ButtonGroup aria-label="Alignment">
      <ToggleButton
        aria-label="Align left"
        @pressed={{is align.current "left"}}
        @onClick={{alignTo "left"}}
      ><AlignIcon @to="left" /></ToggleButton>
      <ToggleButton
        aria-label="Align center"
        @pressed={{is align.current "center"}}
        @onClick={{alignTo "center"}}
      ><AlignIcon @to="center" /></ToggleButton>
      <ToggleButton
        aria-label="Align right"
        @pressed={{is align.current "right"}}
        @onClick={{alignTo "right"}}
      ><AlignIcon @to="right" /></ToggleButton>
    </ButtonGroup>

    <ButtonGroup aria-label="Insert">
      <Button aria-label="Insert link" @tooltip="Insert link (Ctrl + K)" @onClick={{noop}}>
        <LinkIcon />
      </Button>
      <Menu as |menu|>
        <menu.Trigger>More</menu.Trigger>
        <menu.Content as |Items|>
          <Items.Item @onSelect={{noop}}>Strikethrough</Items.Item>
          <Items.Item @onSelect={{noop}}>Code</Items.Item>
          <Items.Separator />
          <Items.Item @onSelect={{noop}}>Clear formatting</Items.Item>
        </menu.Content>
      </Menu>
    </ButtonGroup>
  </Toolbar>
</template>
```

Press Tab to go into the toolbar, then use the arrow keys.

## Segmented buttons

A `ButtonGroup` alone, without a `Toolbar`, is a row of joined buttons.
Each button stays a tab stop of its own.
With `ToggleButton`s, the pressed button shows which option is on.

```gjs live preview no-shadow
import { ButtonGroup, ToggleButton } from "nvp.ui";
import { cell } from "ember-resources";

const view = cell("week");
const show = (value) => () => (view.current = value);
const is = (a, b) => a === b;

<template>
  <ButtonGroup aria-label="Calendar view">
    <ToggleButton @pressed={{is view.current "day"}} @onClick={{show "day"}}>Day</ToggleButton>
    <ToggleButton @pressed={{is view.current "week"}} @onClick={{show "week"}}>Week</ToggleButton>
    <ToggleButton
      @pressed={{is view.current "month"}}
      @onClick={{show "month"}}
    >Month</ToggleButton>
  </ButtonGroup>

  <p>Showing the {{view.current}}.</p>
</template>
```

## Variants

All the `@variant`s of Button work in a group.
Members of a group can have different variants.

```gjs live preview no-shadow
import { Button, ButtonGroup } from "nvp.ui";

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
import { Button, ButtonGroup } from "nvp.ui";

<template>
  <ButtonGroup aria-label="History">
    <Button aria-label="Undo" @tooltip="Undo">↩️</Button>
    <Button aria-label="Redo" @disabled="Nothing to redo">↪️</Button>
    <Button @disabled="The history is empty">Show history</Button>
  </ButtonGroup>
</template>
```

## Vertical

Set `@orientation="vertical"` to join the buttons from top to bottom.
On a `Toolbar`, it also changes the arrow keys to Up and Down.

```gjs live preview no-shadow
import { Button, ButtonGroup, Toolbar } from "nvp.ui";

<template>
  <div style="display: flex; gap: 2rem; align-items: start;">
    <ButtonGroup @orientation="vertical" aria-label="Zoom">
      <Button aria-label="Zoom in">+</Button>
      <Button aria-label="Zoom out">−</Button>
    </ButtonGroup>

    <Toolbar @orientation="vertical" aria-label="Tools">
      <ButtonGroup @orientation="vertical" aria-label="Draw">
        <Button>Pen</Button>
        <Button>Brush</Button>
      </ButtonGroup>
      <ButtonGroup @orientation="vertical" aria-label="Edit">
        <Button>Cut</Button>
        <Button>Copy</Button>
        <Button>Paste</Button>
      </ButtonGroup>
    </Toolbar>
  </div>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

`Toolbar` uses [tabster](https://tabster.io) for the arrow keys.
Call `setupTabster` from `ember-primitives/tabster` once, in the application route:

```ts
import Route from "@ember/routing/route";
import { setupTabster } from "ember-primitives/tabster";

export default class ApplicationRoute extends Route {
  async beforeModel() {
    await setupTabster(this);
  }
}
```

## Accessibility

- `ButtonGroup` has `role="group"`, and `Toolbar` has `role="toolbar"`. Give each one a name with `aria-label` or `aria-labelledby`.
- `Toolbar` follows the [WAI-ARIA toolbar pattern](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/). The toolbar is one tab stop. Left and Right Arrow move the focus between all controls in all groups. Home and End go to the first and the last control. When the focus comes back with Tab, it goes to the control that had it last.
- A button that shows only an icon needs `aria-label`. Put `aria-hidden="true"` on the icon, and add a `@tooltip` for sighted users.
- A `ToggleButton` says "pressed" or "not pressed" to screen readers, and looks pushed in when it is pressed.
- Use a `Toolbar` for 3 or more controls only.

## API Reference

### ButtonGroup

```gjs live no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/button-group"
    @name="Signature"
  />
</template>
```

### Toolbar

```gjs live no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/toolbar" @name="Signature" />
</template>
```

### Styling

| CSS variable                   | description                               |
| :----------------------------- | :---------------------------------------- |
| `--button-group-divider-color` | the line between two `bare` members       |
| `--toolbar-gap`                | the space between two groups in a toolbar |
| `--toolbar-divider-color`      | the line between two groups in a toolbar  |

The group changes the corners and borders of its direct `<button>` and `<a>` children.
A Menu trigger is a `<button>`, so a Menu can be a member too.
