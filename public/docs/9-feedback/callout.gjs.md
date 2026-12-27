# Callout

A box for a part of the page that should stand out, such as a tip in a form, or a warning in documentation.

A callout is part of the content, and doesn't go away. For a message about something that just happened, use a [StatusBar](/Docs/9-feedback/status-bar) or a [Toast](/Docs/9-feedback/toast) instead.

```gjs live preview no-shadow
import { Callout } from "nvp.ui/callout";

<template>
  <div style="display: grid; gap: 1rem;">
    <Callout @variant="tip">
      Press
      <kbd>?</kbd>
      to see all the keyboard shortcuts.
    </Callout>
    <Callout @variant="important">
      The link includes your code, so anyone with the link can read it.
    </Callout>
    <Callout @variant="warning">
      Changing the URL breaks the links that people already have.
    </Callout>
    <Callout @variant="danger">
      Deleting a project also deletes its backups.
    </Callout>
  </div>
</template>
```

## Title

The title is the name of the variant, unless you set `@title`. The content can be anything, like paragraphs, lists, or code.

```gjs live preview no-shadow
import { Callout } from "nvp.ui/callout";

<template>
  <Callout @variant="warning" @title="Warning: back up before you upgrade">
    <p>The upgrade changes the format of your files.</p>
    <ul>
      <li>Older versions can't open the new files.</li>
      <li>There is no way to change them back.</li>
    </ul>
  </Callout>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- A `Callout` has `role="note"`, and is not a live region. Screen readers read it in its place on the page, and don't announce it when it appears.
- The icon is hidden from screen readers, because the default title already says what kind of callout it is. With your own `@title`, include the kind in the text if the reader needs it.
- The title isn't a heading, so it doesn't change the outline of the page.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/callout"
    @name="CalloutSignature"
  />
</template>
```

### State Attributes

|       key        | description                |
| :--------------: | :------------------------- |
| `[data-variant]` | the variant of the callout |

### Styling

| CSS variable            | default                                      |
| :---------------------- | :------------------------------------------- |
| `--callout-color`       | the color of the edge, per variant           |
| `--callout-background`  | `--callout-color` at 12%                     |
| `--callout-title-color` | `--callout-color`, mixed with `--color-text` |
| `--callout-padding`     | `--padding-3` `--padding-4`                  |
| `--callout-edge-width`  | `0.25rem`                                    |
