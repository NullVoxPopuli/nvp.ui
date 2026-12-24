# Toolbar

Puts controls and [ButtonGroups](/Docs/6-actions/button-group) in a row, with a line between each group.
The whole toolbar is one tab stop, so press Tab to get to the toolbar, and then use the arrow keys.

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

Touch screens don't show `title`s or tooltips, so there, an icon on its own doesn't say what a button does.
To help with that, put a `Label` in each icon button, and add a `LabelsToggle`, which turns the icons into a menu of text buttons until the next action.

For a horizontal toolbar, the menu is in reverse order, so that the right end of the row is at the top, next to the corner that the menu opens from. For a vertical toolbar, the menu has the same order as the column.

By default, the toggle is only shown on touch screens. This demo uses `@showOn="always"`, so that you can try it with a mouse.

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
        --toolbar-menu-shadow: 0 2px 8px rgb(0 0 0 / 0.3);

        position: absolute;
        top: 0;
        right: 0;
      }
      .controls > * {
        background: var(--color-page-background);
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

If you have a component that renders a control in a toolbar, it can import `ToolbarLabel` from `nvp.ui/toolbar`, which is the same component as the yielded `Label`.

Labels are on the start side of their icon, and the menu is as wide as the longest label and its icon.
The menu is a column, so the toolbar changes size when it opens. If you want the menu to go over other content instead, put the toolbar in a corner with `position: absolute`, like in the demo.

`--toolbar-menu-shadow` adds a shadow under the menu.

## Orientation

`@orientation="vertical"` puts the controls in a column, and then it's the Up and Down arrows that move the focus.

`@orientation="auto"` is for toolbars on the edge of a panel that can get narrow, like a code editor on a phone. The size of the panel decides the direction:

- 480px wide or less: the toolbar is a column
- wider than that: the toolbar is a row
- if the column would be taller than the panel, the toolbar stays a row

For the toolbar to be able to measure the panel, it needs to be directly in the panel, and the panel needs to be a [CSS container](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_containment/Container_queries):

```css
.panel {
  container-type: inline-size;
}
```

Without `container-type`, there's no width to measure, so the toolbar stays a row.

Drag the resize handle in the bottom-right corner of the frame to see it change.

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
        --toolbar-menu-shadow: 0 2px 8px rgb(0 0 0 / 0.3);

        position: absolute;
        top: 0;
        right: 0;
      }
      .controls > * {
        background: var(--color-page-background);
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
- `Toolbar` follows the [WAI-ARIA toolbar pattern](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/). It's one tab stop, the arrow keys move between all the controls in all the groups, and Home and End go to the first and last control. Tabbing back into the toolbar returns to the control that had the focus last.
- `aria-orientation` always matches the layout, including with `@orientation="auto"`, and while the labels are shown.
- Only use a `Toolbar` when there are 3 or more controls.
- A `Label` is the name of its control for screen readers, even while it's hidden.
- In the menu, the Down arrow always moves the focus down on the screen, even when the menu is in reverse order.
- The `LabelsToggle` is a toggle button named "Show labels". Escape hides the labels and puts the focus back on it.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/toolbar/component"
    @name="Signature"
  />
</template>
```

### Styling

| CSS variable                | description                                       |
| :-------------------------- | :------------------------------------------------ |
| `--toolbar-gap`             | the space between two groups in a toolbar         |
| `--toolbar-divider-color`   | the line between two groups in a toolbar          |
| `--toolbar-menu-background` | the background of the menu, while the labels show |
| `--toolbar-menu-shadow`     | the `box-shadow` of the menu                      |

The toggle has the class `nvp__toolbar__labels-toggle`. Its styles have zero specificity, so any class from your app wins.
