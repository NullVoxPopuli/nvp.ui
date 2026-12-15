# Toolbar

A `Toolbar` puts controls and [ButtonGroups](/Docs/5-actions/button-group) in a row, with a line between two groups.
The toolbar is one tab stop: press Tab to go into the toolbar, then use the arrow keys.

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

## Labels for icons

A touch screen shows no `title` and no tooltips, so an icon alone does not say what a button does.
Put a `Label` in each icon button, and add a `LabelsToggle`.
The toggle changes the icons into a menu of text buttons, until the next action.
The menu of a horizontal toolbar is in reverse order: the right end of the row is at the top, next to the corner where the menu opens.
The menu of a vertical toolbar keeps the order of the column.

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

<template>
  <div class="editor">
    <pre class="content" aria-hidden="true">{{CODE}}</pre>

    <Toolbar aria-label="Editor" class="controls" as |t|>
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
  </div>

  <p>Last action: {{last.value}}. Files: {{if files.value "shown" "hidden"}}.</p>

  <style>
    @scope {
      .editor {
        position: relative;
        height: 18rem;
        overflow: hidden;
        border: 1px solid light-dark(rgba(0, 0, 0, 0.15), rgba(255, 255, 255, 0.1));
        border-radius: 0.5rem;
      }
      .content {
        margin: 0;
        padding: 1rem;
        filter: blur(3px);
        opacity: 0.6;
      }
      .controls {
        position: absolute;
        top: 0;
        right: 0;
      }
      .controls > * {
        background: var(--color-page-background);
      }
      .controls[data-labels] {
        filter: drop-shadow(0 2px 4px rgb(0 0 0 / 0.3));
      }
    }
  </style>
</template>

const CODE = `import { Toolbar } from "nvp.ui/toolbar";

export const Editor = <template>
  <Toolbar aria-label="Editor" as |t|>
    {{! the controls }}
  </Toolbar>
</template>;`;

const files = tracked(false);
const last = tracked("nothing");

const run = (name) => () => (last.value = name);
const toggleFiles = () => (files.value = !files.value);
```

A component that renders a control in a toolbar can import `ToolbarLabel` from `nvp.ui/toolbar`.
It is the same component as the yielded `Label`.

Each label shows on the left side of its icon, and its control grows with it.
The menu is as wide as the longest label and its icon, and the background of the toolbar is behind the whole menu.
A horizontal toolbar with labels is always laid out as its menu, also while it shows a row of icons.
So style the controls for the row, not the box of the toolbar.
The row ends at the right edge of that box, so the toolbar goes to the end of its line, and the menu opens below that corner.
In a horizontal toolbar, each icon moves along a diagonal to the column below the last control, and its label shows on the way.
The change uses CSS transitions with no delays, so a second tap during the change turns it around from where it is.
A `filter` or a `box-shadow` that you give to the toolbar with `[data-labels]` changes with the menu.

The animation needs:

- Controls directly in the toolbar, with no `ButtonGroup`.
- `--toolbar-control-size`: the width of a control that shows only its icon. CSS cannot measure a control. The default is a 1em icon in a `Button`. Set it if your controls have another size.
- In a horizontal toolbar: controls of the same height, and a browser with [`sibling-index()`](https://developer.mozilla.org/en-US/docs/Web/CSS/sibling-index).

Without these, or with `prefers-reduced-motion: reduce`, the change is immediate.

## Orientation

Set `@orientation="vertical"` to put the controls in a column.
Up and Down Arrow then move the focus.

Set `@orientation="auto"` for a toolbar on the edge of a panel that can be narrow, for example a code editor on a phone.
The toolbar then picks its direction from the size of the panel:

- If the panel is 480px wide or less, the toolbar is a column.
- If the panel is wider, the toolbar is a row.
- If the column is taller than the panel, the toolbar stays a row.

To let the toolbar measure the panel, put the toolbar directly in the panel, and make the panel a [CSS container](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_containment/Container_queries):

```css
.panel {
  container-type: inline-size;
}
```

Without `container-type`, the toolbar cannot measure the width, so it stays a row.

Drag the resize handle of the frame (bottom-right corner) to see the change.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Toolbar } from "nvp.ui/toolbar";
import Add from "@material-symbols/svg-600/outlined/add.svg";
import Remove from "@material-symbols/svg-600/outlined/remove.svg";
import Fit from "@material-symbols/svg-600/outlined/fit_screen.svg";

<template>
  <div class="frame">
    <p class="content" aria-hidden="true">A map, a canvas, or an editor.</p>

    <Toolbar @orientation="auto" aria-label="Zoom" class="controls" as |t|>
      <Button @variant="bare" title="Zoom in">
        <Add width="1em" height="1em" fill="currentColor" aria-hidden="true" />
        <t.Label>Zoom in</t.Label>
      </Button>
      <Button @variant="bare" title="Zoom out">
        <Remove width="1em" height="1em" fill="currentColor" aria-hidden="true" />
        <t.Label>Zoom out</t.Label>
      </Button>
      <Button @variant="bare" title="Fit to screen">
        <Fit width="1em" height="1em" fill="currentColor" aria-hidden="true" />
        <t.Label>Fit to screen</t.Label>
      </Button>
      <t.LabelsToggle @showOn="always" />
    </Toolbar>
  </div>

  <style>
    @scope {
      .frame {
        container-type: size;
        position: relative;
        resize: both;
        overflow: auto;
        width: min(36rem, 100%);
        height: 14rem;
        min-width: 10rem;
        min-height: 6rem;
        max-width: 100%;
        border: 1px solid light-dark(rgba(0, 0, 0, 0.15), rgba(255, 255, 255, 0.1));
        border-radius: 0.5rem;
      }
      .content {
        margin: 0;
        padding: 1rem;
        filter: blur(3px);
        opacity: 0.6;
      }
      .controls {
        position: absolute;
        top: 0;
        right: 0;
      }
      .controls > * {
        background: var(--color-page-background);
      }
      .controls[data-labels] {
        filter: drop-shadow(0 2px 4px rgb(0 0 0 / 0.3));
      }
    }
  </style>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

`Toolbar` needs [tabster](https://tabster.io) for the arrow keys. See [Set up](/Docs/1-get-started/intro#set-up).

## Accessibility

- `Toolbar` has `role="toolbar"`. Give it a name with `aria-label` or `aria-labelledby`.
- `Toolbar` follows the [WAI-ARIA toolbar pattern](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/). The toolbar is one tab stop. The arrow keys move the focus between all controls in all groups. Home and End go to the first and the last control. When the focus comes back with Tab, it goes to the control that had it last.
- `aria-orientation` always matches the layout, also with `@orientation="auto"` and while the labels show.
- Use a `Toolbar` for 3 or more controls only.
- A `Label` is the name of its control for screen readers, also while it is hidden.
- In the menu, Down Arrow always moves the focus down on the screen, also when the menu is in reverse order.
- The `LabelsToggle` is a toggle button with the name "Show labels". Escape hides the labels and puts the focus back on it.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/toolbar" @name="Signature" />
</template>
```

### Styling

| CSS variable                | description                                       |
| :-------------------------- | :------------------------------------------------ |
| `--toolbar-gap`             | the space between two groups in a toolbar         |
| `--toolbar-divider-color`   | the line between two groups in a toolbar          |
| `--toolbar-menu-background` | the background of the menu, while the labels show |
| `--toolbar-control-size`    | the width of a control that shows only its icon   |

The toggle has the class `nvp__toolbar__labels-toggle`. Its styles have zero specificity, so a class from your app wins.
