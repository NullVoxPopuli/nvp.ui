# Keys

`Key` shows one key of the keyboard, and `KeyCombo` shows keys that are pressed together. They look like keycaps, and are sized to fit in a line of text, a menu, or a tooltip.

They're the [`Key` and `KeyCombo` from ember-primitives](https://ember-primitives.pages.dev/3-ui/key-combo) with styles, so each key is a `<kbd>` element.

```gjs live preview no-shadow
import { Key, KeyCombo } from "nvp.ui/keys";

<template>
  <p>Press <Key>Esc</Key> to close the dialog.</p>
  <p>Press <KeyCombo @keys="Ctrl+Shift+Z" @mac="⌘+Shift+Z" /> to redo the last change.</p>
</template>
```

## Mac keys

`@mac` is the combo to show on a Mac, and all other platforms show `@keys`. So on a Mac, the combo above is `⌘+Shift+Z`, and VoiceOver reads ⌘ as "command".

Strings are split on `+`, so if you need to show the `+` key, pass an array:

```gjs live preview no-shadow
import { KeyCombo } from "nvp.ui/keys";

const zoomIn = ["Ctrl", "+"];
const zoomInMac = ["⌘", "+"];

<template>
  <p>Zoom in with <KeyCombo @keys={{zoomIn}} @mac={{zoomInMac}} />.</p>
</template>
```

## A list of shortcuts

`Shortcuts` is a description list (`<dl>`), where each `Item` puts the keys in a `<dt>`, and what they do in a `<dd>`.
For keys that aren't a single combo, like a range, use the `<:keys>` block.

```gjs live preview no-shadow
import { Key, Shortcuts } from "nvp.ui/keys";

<template>
  <h2 id="shortcuts-title">Keys</h2>
  <Shortcuts aria-labelledby="shortcuts-title" as |s|>
    <s.Item>
      <:keys><Key>1</Key> to <Key>9</Key></:keys>
      <:default>Go back that many seconds</:default>
    </s.Item>
    <s.Item @keys="0">Go back 10 seconds</s.Item>
    <s.Item>
      <:keys><Key>[</Key> and <Key>]</Key></:keys>
      <:default>Set the loop start or end to now</:default>
    </s.Item>
    <s.Item @keys="K">Play or pause</s.Item>
    <s.Item @keys="Ctrl+Z" @mac="⌘+Z">Undo a marker move</s.Item>
    <s.Item @keys="Ctrl+Shift+Z" @mac="⌘+Shift+Z">Redo a marker move</s.Item>
  </Shortcuts>
</template>
```

## In a menu or a tooltip

The keys take their size from the text around them, so they fit in a small tooltip as well.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { KeyCombo } from "nvp.ui/keys";
import { Menu } from "nvp.ui/menu";
import Undo from "@material-symbols/svg-600/outlined/undo.svg";

const noop = () => {};

const Hint = <template>Undo the last change (<KeyCombo @keys="Ctrl+Z" @mac="⌘+Z" />)</template>;

<template>
  <div style="display: flex; gap: 1rem; align-items: start;">
    <Button aria-label="Undo" @tooltip={{Hint}}><Undo
        width="1em"
        height="1em"
        fill="currentColor"
        aria-hidden="true"
      /></Button>

    <Menu as |menu|>
      <menu.Trigger>Edit</menu.Trigger>
      <menu.Content as |Items|>
        <Items.Item @onSelect={{noop}}>
          Undo
          <KeyCombo @keys="Ctrl+Z" @mac="⌘+Z" />
        </Items.Item>
        <Items.Item @onSelect={{noop}}>
          Redo
          <KeyCombo @keys="Ctrl+Shift+Z" @mac="⌘+Shift+Z" />
        </Items.Item>
      </menu.Content>
    </Menu>
  </div>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- Each key is a `<kbd>` element, which is the HTML element for keyboard input
- The `+` between the keys of a combo is text, so screen readers read "Ctrl plus Z"
- `Shortcuts` is a `<dl>`, so screen readers announce a list, and how many items it has
  - each item is a `<div>` with one `<dt>` and one `<dd>`, which HTML allows in a `<dl>`
  - give the list a name with `aria-labelledby` or `aria-label`, for example from a heading above it
- The keys only _show_ a shortcut, they don't add a key handler

## API Reference

### Key

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/keys" @name="KeySignature" />
</template>
```

### KeyCombo

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/keys"
    @name="KeyComboSignature"
  />
</template>
```

### Shortcuts

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/keys"
    @name="ShortcutsSignature"
  />
</template>
```

### ShortcutSignature

The signature of `Item`, which `Shortcuts` yields.

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/keys"
    @name="ShortcutSignature"
  />
</template>
```

### Styling

A parent element can set these variables for all the keys in it.

| CSS variable             | default                                |
| :----------------------- | :------------------------------------- |
| `--key-font-size`        | `0.8em`                                |
| `--key-font-weight`      | `600`                                  |
| `--key-padding-block`    | `0.35em`                               |
| `--key-padding-inline`   | `0.4em`                                |
| `--key-radius`           | `0.3em`                                |
| `--key-text-transform`   | `none`                                 |
| `--key-background-color` | `--color-text` at 12% over the surface |
| `--key-border-color`     | `--color-text` at 35%                  |
| `--key-shadow-color`     | `--color-text` at 20%                  |
| `--key-color`            | `--color-text` at 80%                  |

| class                   | element                    |
| :---------------------- | :------------------------- |
| `.nvp__key`             | the `<kbd>` of `Key`       |
| `.nvp__key-combo`       | the `<span>` of `KeyCombo` |
| `.nvp__shortcuts`       | the `<dl>` of `Shortcuts`  |
| `.nvp__shortcuts__item` | the `<div>` of each `Item` |
