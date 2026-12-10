# Icons

These are all the icons that nvp.ui components and this docs site draw.
They come from Material Symbols, except where Material Symbols has no match.
The full license text is in [THIRD-PARTY-NOTICES.md](https://github.com/NullVoxPopuli/nvp.ui/blob/main/THIRD-PARTY-NOTICES.md).

The icons are private to nvp.ui, so apps cannot import them.

## Motion

Some icons move to show a change of state:

- `arrow-drop-down` in MenuButton points up while the menu is open.
- `chevron-right` in FileTree turns down while the folder is open.
- `light-mode` and `dark-mode` in ThemeToggle turn in when the ball moves away.
- `open-in-new` in ExternalLink moves toward its corner on hover and focus.

If the user asks for reduced motion (`prefers-reduced-motion`), the icons change with no motion.

## Material Symbols

[Material Symbols](https://fonts.google.com/icons) by Google.
The icons use the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).

```gjs live no-shadow
import {
  Add,
  ArrowDownward,
  ArrowDropDown,
  ArrowUpward,
  Check,
  ChevronLeft,
  ChevronRight,
  Close,
  Code,
  CodeOff,
  CropSquareOutline,
  CropSquareOutlineSharp,
  DarkMode,
  EditOutline,
  LightMode,
  NoteAddOutline,
  OpenInNew,
  Person,
  Redo,
  Refresh,
  Remove,
  Search,
  Undo,
  UnfoldMore,
  Upload,
  VolumeOff,
  VolumeUp,
} from "#src/components/-private/icons/material-symbols.gts";

<template>
  <ul class="docs-icons">
    <li><LightMode /><code>light-mode</code><span>ThemeToggle</span></li>
    <li><DarkMode /><code>dark-mode</code><span>ThemeToggle</span></li>
    <li><OpenInNew /><code>open-in-new</code><span>ExternalLink</span></li>
    <li><NoteAddOutline /><code>note-add-outline</code><span>FileTree</span></li>
    <li><Upload /><code>upload</code><span>FileTree</span></li>
    <li><EditOutline /><code>edit-outline</code><span>FileTree</span></li>
    <li><Close /><code>close</code><span>FileTree, Dialog, Toast, StatusBar, BrowserWindow, Search</span></li>
    <li><ChevronRight /><code>chevron-right</code><span>FileTree, BrowserWindow</span></li>
    <li><Person /><code>person</code><span>Avatar</span></li>
    <li><ArrowDropDown /><code>arrow-drop-down</code><span>MenuButton</span></li>
    <li><Check /><code>check</code><span>MenuButton</span></li>
    <li><Add /><code>add</code><span>BrowserWindow</span></li>
    <li><Remove /><code>remove</code><span>BrowserWindow</span></li>
    <li><CropSquareOutlineSharp /><code>crop-square-outline-sharp</code><span
      >BrowserWindow</span></li>
    <li><CropSquareOutline /><code>crop-square-outline</code><span>BrowserWindow</span></li>
    <li><ChevronLeft /><code>chevron-left</code><span>BrowserWindow</span></li>
    <li><Refresh /><code>refresh</code><span>BrowserWindow</span></li>
    <li><Code /><code>code</code><span>Docs site header</span></li>
    <li><CodeOff /><code>code-off</code><span>Docs site header</span></li>
    <li><Search /><code>search</code><span>Search, Docs site header</span></li>
    <li><UnfoldMore /><code>unfold-more</code><span>Table</span></li>
    <li><ArrowUpward /><code>arrow-upward</code><span>Table</span></li>
    <li><ArrowDownward /><code>arrow-downward</code><span>Table</span></li>
    <li><Undo /><code>undo</code><span>Docs examples</span></li>
    <li><Redo /><code>redo</code><span>Docs examples</span></li>
    <li><VolumeUp /><code>volume-up</code><span>Docs examples</span></li>
    <li><VolumeOff /><code>volume-off</code><span>Docs examples</span></li>
  </ul>
</template>
```

## nvp.ui

Material Symbols has no match for these icons, so nvp.ui draws them itself.
They use the nvp.ui MIT license.

```gjs live no-shadow
import { Sparkle } from "#src/components/-private/icons/nvp.gts";

<template>
  <ul class="docs-icons">
    <li>
      <Sparkle fill="currentColor" width="1em" height="1em" />
      <code>Sparkle</code>
      <span>Sparkles</span>
    </li>
  </ul>
</template>
```
