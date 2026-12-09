# Icons

These are all the icons that nvp.ui components draw.
Most come from open icon sets, and each set below names its license.
The full license texts are in [THIRD-PARTY-NOTICES.md](https://github.com/NullVoxPopuli/nvp.ui/blob/main/THIRD-PARTY-NOTICES.md).

The icons are private to nvp.ui, so apps cannot import them.

## Font Awesome Free

[Font Awesome Free 6.4.2](https://fontawesome.com) by Fonticons, Inc.
The icons use the [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) license.

```gjs live no-shadow
import { ArrowUpRightFromSquare, Moon, Sun } from "#src/components/-private/icons/font-awesome.gts";

<template>
  <ul class="docs-icons">
    <li><Sun /><code>solid/sun</code><span>ThemeToggle</span></li>
    <li><Moon /><code>solid/moon</code><span>ThemeToggle</span></li>
    <li>
      <ArrowUpRightFromSquare />
      <code>solid/arrow-up-right-from-square</code>
      <span>ExternalLink</span>
    </li>
  </ul>
</template>
```

## Material Design Icons

[Material Design Icons](https://pictogrammers.com/library/mdi/) by Pictogrammers.
The icons use the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).

```gjs live no-shadow
import {
  ChevronRight,
  Close,
  FilePlusOutline,
  PencilOutline,
  TrayArrowUp,
} from "#src/components/-private/icons/material-design-icons.gts";

<template>
  <ul class="docs-icons">
    <li><FilePlusOutline /><code>mdi:file-plus-outline</code><span>FileTree</span></li>
    <li><TrayArrowUp /><code>mdi:tray-arrow-up</code><span>FileTree</span></li>
    <li><PencilOutline /><code>mdi:pencil-outline</code><span>FileTree</span></li>
    <li><Close /><code>mdi:close</code><span>FileTree</span></li>
    <li><ChevronRight /><code>mdi:chevron-right</code><span>FileTree</span></li>
  </ul>
</template>
```

## Material Icons

[Material Icons](https://fonts.google.com/icons) by Google.
The icons use the [Apache License 2.0](https://www.apache.org/licenses/LICENSE-2.0).
nvp.ui scales the person up 1.2 times.

```gjs live no-shadow
import { Person } from "#src/components/-private/icons/material-icons.gts";

<template>
  <ul class="docs-icons">
    <li><Person /><code>baseline/person</code><span>Avatar</span></li>
  </ul>
</template>
```

## Octicons

[Octicons](https://primer.style/octicons) by GitHub.
The icons use the MIT license.

```gjs live no-shadow
import { Check, TriangleDown } from "#src/components/-private/icons/octicons.gts";

<template>
  <ul class="docs-icons">
    <li><TriangleDown /><code>triangle-down-16</code><span>MenuButton</span></li>
    <li><Check /><code>check-16</code><span>MenuButton</span></li>
  </ul>
</template>
```

## nvp.ui

nvp.ui draws these icons itself.
They use the nvp.ui MIT license.

```gjs live no-shadow
import {
  Back,
  Cross,
  Forward,
  Maximize,
  Minimize,
  Plus,
  Reload,
  Sparkle,
} from "#src/components/-private/icons/nvp.gts";

<template>
  <ul class="docs-icons">
    <li>
      <Cross stroke-width="1.5" stroke-linecap="round" />
      <code>Cross</code>
      <span>Dialog, Toast, StatusBar, BrowserWindow</span>
    </li>
    <li>
      <Plus stroke-width="1.5" stroke-linecap="round" />
      <code>Plus</code>
      <span>BrowserWindow</span>
    </li>
    <li>
      <Minimize stroke-width="1.5" stroke-linecap="round" />
      <code>Minimize</code>
      <span>BrowserWindow</span>
    </li>
    <li>
      <Maximize stroke-width="1.5" />
      <code>Maximize</code>
      <span>BrowserWindow</span>
    </li>
    <li>
      <Back stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
      <code>Back</code>
      <span>BrowserWindow</span>
    </li>
    <li>
      <Forward stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
      <code>Forward</code>
      <span>BrowserWindow</span>
    </li>
    <li>
      <Reload stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
      <code>Reload</code>
      <span>BrowserWindow</span>
    </li>
    <li>
      <Sparkle fill="currentColor" width="1em" height="1em" />
      <code>Sparkle</code>
      <span>Sparkles</span>
    </li>
  </ul>
</template>
```
