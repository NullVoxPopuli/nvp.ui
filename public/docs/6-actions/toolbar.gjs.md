# Toolbar

A row of controls and [ButtonGroups](/Docs/6-actions/button-group), with a line between groups.
The toolbar is one tab stop. The arrow keys move between its controls.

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

Touch screens show no tooltips, so an icon-only button has nothing to explain it.
Put a `Label` in each button, and add a `LabelsToggle`. The toggle turns the toolbar into a menu with visible labels, until the user picks an action.

The toggle appears only on touch screens. This demo uses `@showOn="always"`.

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

To use `Label` in your own component, import `ToolbarLabel` from `nvp.ui/toolbar`.

The menu changes the size of the toolbar. To keep the content around it in place, position the toolbar absolutely, as in the demo.

A horizontal toolbar opens as a menu in reverse order, with the last control at the top. A vertical toolbar keeps its order.

## Orientation

`@orientation="vertical"` puts the controls in a column. The up and down arrow keys then move focus.

`@orientation="auto"` picks the direction from the size of the panel that the toolbar is in, for example a code editor.
The toolbar is a column when the panel is 480px wide or less and tall enough for the column. Otherwise, it is a row.

Put the toolbar directly in the panel, and make the panel a [CSS container](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_containment/Container_queries):

```css
.panel {
  container-type: inline-size;
}
```

Without `container-type`, the toolbar stays a row.

Drag the resize handle in the bottom-right corner of the frame:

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

`Toolbar` needs [tabster](/Docs/1-get-started/intro#set-up) for the arrow keys.

## Accessibility

- `Toolbar` follows the [WAI-ARIA toolbar pattern](https://www.w3.org/WAI/ARIA/apg/patterns/toolbar/). Name it with `aria-label` or `aria-labelledby`.
- Home and End go to the first and last control. Tab returns to the last focused control.
- `aria-orientation` always matches the layout.
- Use a toolbar for 3 or more controls.
- A `Label` names its control for screen readers, even when it is hidden.
- The `LabelsToggle` is a toggle button named "Show labels". Escape hides the labels, and focuses the toggle.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/toolbar" @name="Signature" />
</template>
```

### Styling

| CSS variable                | description                         |
| :-------------------------- | :---------------------------------- |
| `--toolbar-gap`             | the gap between groups              |
| `--toolbar-divider-color`   | the line between groups             |
| `--toolbar-menu-background` | the background of the labels menu   |
| `--toolbar-menu-shadow`     | the `box-shadow` of the labels menu |

To style the toggle, use the class `nvp__toolbar__labels-toggle`. Its default styles have zero specificity.
