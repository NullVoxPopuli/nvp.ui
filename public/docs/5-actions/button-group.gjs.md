# ButtonGroup and Toolbar

`ButtonGroup` joins buttons into one shape: the buttons share their borders, and only the outer corners are round.
`Toolbar` puts groups in a row with a line between them, and makes the row one tab stop.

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

## Toolbar

A `Toolbar` puts groups in a row, with a line between them.
Press Tab to go into the toolbar, then use the arrow keys.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ButtonGroup } from "nvp.ui/button-group";
import { Toolbar } from "nvp.ui/toolbar";

<template>
  <Toolbar aria-label="Editor">
    <ButtonGroup aria-label="History">
      <Button>Undo</Button>
      <Button>Redo</Button>
    </ButtonGroup>
    <ButtonGroup aria-label="Clipboard">
      <Button>Cut</Button>
      <Button>Copy</Button>
      <Button>Paste</Button>
    </ButtonGroup>
  </Toolbar>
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
On a `Toolbar`, it also changes the arrow keys to Up and Down.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ButtonGroup } from "nvp.ui/button-group";
import { Toolbar } from "nvp.ui/toolbar";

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

## Labels for icons

A touch screen shows no `title` and no tooltips, so an icon alone does not say what a button does.
Put a `Label` in each icon button, and add a `LabelsToggle`.
The toggle changes the icons into text buttons in a column, until the next action.
A component that renders a control in a toolbar can import `ToolbarLabel` from `nvp.ui/toolbar`, which is the same as the yielded `Label`.

By default, the toggle shows only on touch screens.
This demo uses `@showOn="always"`, so that you can try it with a mouse.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { ToggleButton } from "nvp.ui/toggle-button";
import { Toolbar } from "nvp.ui/toolbar";
import { tracked } from "@glimmer/tracking";
import CropSquare from "@material-symbols/svg-600/outlined/crop_square.svg";
import FolderOpen from "@material-symbols/svg-600/outlined/folder_open.svg";
import FormatAlignLeft from "@material-symbols/svg-600/outlined/format_align_left.svg";
import Rotate from "@material-symbols/svg-600/outlined/rotate_90_degrees_cw.svg";

const files = tracked(false);
const last = tracked("nothing");

const run = (name) => () => (last.value = name);
const toggleFiles = () => (files.value = !files.value);

<template>
  <Toolbar aria-label="Editor" as |t|>
    <Button @variant="bare" title="Maximize editor" @onClick={{run "Maximize editor"}}>
      <CropSquare width="1em" height="1em" fill="currentColor" aria-hidden="true" />
      <t.Label>Maximize editor</t.Label>
    </Button>
    <ToggleButton
      @variant="bare"
      title="Show files"
      @pressed={{files.value}}
      @onClick={{toggleFiles}}
    >
      <FolderOpen width="1em" height="1em" fill="currentColor" aria-hidden="true" />
      <t.Label>Show files</t.Label>
    </ToggleButton>
    <Button @variant="bare" title="Format document" @onClick={{run "Format document"}}>
      <FormatAlignLeft width="1em" height="1em" fill="currentColor" aria-hidden="true" />
      <t.Label>Format document</t.Label>
    </Button>
    <Button @variant="bare" title="Rotate layout" @onClick={{run "Rotate layout"}}>
      <Rotate width="1em" height="1em" fill="currentColor" aria-hidden="true" />
      <t.Label>Rotate layout</t.Label>
    </Button>
    <t.LabelsToggle @showOn="always" />
  </Toolbar>

  <p>Last action: {{last.value}}. Files: {{if files.value "shown" "hidden"}}.</p>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

`Toolbar` needs [tabster](https://tabster.io) for the arrow keys. See [Set up](/Docs/1-get-started/intro#set-up).

## Accessibility

- `ButtonGroup` has `role="group"`, and `Toolbar` has `role="toolbar"`. Give each one a name with `aria-label` or `aria-labelledby`.
- `Toolbar` follows the [WAI-ARIA toolbar pattern](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/). The toolbar is one tab stop. Left and Right Arrow move the focus between all controls in all groups. Home and End go to the first and the last control. When the focus comes back with Tab, it goes to the control that had it last.
- A button that shows only an icon needs `aria-label`. Put `aria-hidden="true"` on the icon, and add a `@tooltip` for sighted users.
- A `ToggleButton` says "pressed" or "not pressed" to screen readers, and looks pushed in when it is pressed.
- Use a `Toolbar` for 3 or more controls only.
- A `Label` is the name of its control for screen readers, also while it is hidden. So an icon button with a `Label` needs no `aria-label`. Keep one label per control: a toggle says its state with `aria-pressed`, not with a new label.
- The `LabelsToggle` is a toggle button with the name "Show labels". Escape hides the labels and puts the focus back on it.

## API Reference

### ButtonGroup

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

### Toolbar

```gjs live preview no-shadow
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

The toggle has the class `nvp__toolbar__labels-toggle`. Its styles have zero specificity, so a class from your app wins.

The group changes the corners and borders of its direct `<button>` and `<a>` children.
A Menu trigger is a `<button>`, so a Menu can be a member too.
