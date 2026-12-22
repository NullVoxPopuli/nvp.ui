# Search

A search field with a list of results, for example for a command palette.
It is a styled [`CommandPalette` from ember-primitives](https://ember-primitives.pages.dev/5-floaty-bits/command-palette).

The component does not filter. Filter in `@onQueryChange`, and pass the matches to `@items`.

```gjs live preview no-shadow
import { Search } from "nvp.ui/search";
import { tracked } from "@glimmer/tracking";

const FRUITS = [
  { label: "Apple", description: "Crisp, red or green" },
  { label: "Banana", description: "Soft and sweet" },
  { label: "Cherry", description: "Small, with a stone" },
  { label: "Grape", description: "Grows in bunches" },
  { label: "Lemon", description: "Sour, yellow" },
  { label: "Mango", description: "Tropical, orange inside" },
];

const query = tracked("");
const picked = tracked("nothing yet");

const results = () =>
  FRUITS.filter((fruit) => fruit.label.toLowerCase().includes(query.value.trim().toLowerCase()));

const setQuery = (value) => (query.value = value);
const pick = (fruit) => (picked.value = fruit.label);

<template>
  <div class="search-basic">
    <Search
      @label="Find a fruit"
      @items={{(results)}}
      @onQueryChange={{setQuery}}
      @onSelect={{pick}}
    />
  </div>

  <p>You picked: {{picked.value}}</p>

  <style>
    .search-basic {
      max-width: 24rem;
    }
  </style>
</template>
```

## In a tile tree

Search renders in place, so it can go in a [Tile](/Docs/4-tiling/tile). Pick a note to open it in a new tile.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Search } from "nvp.ui/search";
import { Tile, TileTree } from "nvp.ui/tile-tree";
import { trackedArray } from "@ember/reactive/collections";
import { tracked } from "@glimmer/tracking";

const NOTES = [
  {
    label: "Groceries",
    description: "Milk, eggs, bread, and coffee",
    text: "Milk, eggs, bread, and coffee. Apples if they look good.",
  },
  {
    label: "Release plan",
    description: "Tag on Friday, after the docs build",
    text: "Tag on Friday, after the docs build. Write the changelog first.",
  },
  {
    label: "Book list",
    description: "Three novels and a cookbook",
    text: "Three novels and a cookbook. Ask the library about the second one.",
  },
  {
    label: "Garden",
    description: "Plant the tomatoes in May",
    text: "Plant the tomatoes in May. Water the basil each morning.",
  },
  {
    label: "Trip",
    description: "Train at 9:40, seat 42",
    text: "Train at 9:40, seat 42. Bring the charger and a coffee.",
  },
];

const query = tracked("");
const windows = trackedArray([{ kind: "search" }, { kind: "note", note: NOTES[0] }]);

const results = () => {
  const words = query.value.trim().toLowerCase();

  return NOTES.filter((note) => `${note.label} ${note.text}`.toLowerCase().includes(words));
};

const setQuery = (value) => (query.value = value);

const isOpen = (kind, note) =>
  windows.some((item) => item.kind === kind && (!note || item.note === note));

function openSearch() {
  if (!isOpen("search")) windows.push({ kind: "search" });
}

function openNote(note) {
  if (!isOpen("note", note)) windows.push({ kind: "note", note });
}

function close(item) {
  windows.splice(windows.indexOf(item), 1);
}

<template>
  <div class="search-tiles">
    <div>
      <Button @onClick={{openSearch}} @variant="primary">Search notes</Button>
    </div>

    <TileTree @tiles={{windows}} class="search-tiles__container" as |item|>
      {{#if (eq item.kind "search")}}
        <Tile @title="Search" @decorations={{false}} @onClose={{fn close item}}>
          <Search
            @autofocus={{true}}
            @label="Search notes"
            @query={{query.value}}
            @items={{(results)}}
            @onQueryChange={{setQuery}}
            @onSelect={{openNote}}
          />
        </Tile>
      {{else}}
        <Tile @title={{item.note.label}} @onClose={{fn close item}}>
          <p>{{item.note.text}}</p>
        </Tile>
      {{/if}}
    </TileTree>
  </div>

  <style>
    .search-tiles {
      display: flex;
      flex-direction: column;
      gap: var(--gap-2);
      height: 28rem;
    }

    .search-tiles__container {
      flex: 1 1 auto;
      border: var(--border-width) var(--border-style) var(--border-color);
      border-radius: var(--radius);
    }

    .search-tiles .nvp__search {
      height: 100%;
    }
  </style>
</template>
```

## In a window

For a command palette, put the search in a [Floating Window](/Docs/10-overlays/floating-window) with `@decorations={{false}}`, and set `@autofocus`.
Close the window when the user picks an item. Escape closes it too.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Search } from "nvp.ui/search";
import { FloatingWindow } from "nvp.ui/floating-window";
import { tracked } from "@glimmer/tracking";

const COMMANDS = [
  { label: "New file", description: "Start an empty file" },
  { label: "Open recent", description: "Pick from the last ten files" },
  { label: "Toggle theme", description: "Switch between light and dark" },
  { label: "Format document", description: "Run the formatter on this file" },
  { label: "Close all", description: "Close every open file" },
];

const isOpen = tracked(false);
const query = tracked("");
const ran = tracked("nothing yet");

const results = () =>
  COMMANDS.filter((command) =>
    command.label.toLowerCase().includes(query.value.trim().toLowerCase()),
  );

const setQuery = (value) => (query.value = value);
const open = () => (isOpen.value = true);

const close = () => {
  isOpen.value = false;
  query.value = "";
};

const run = (command) => {
  ran.value = command.label;
  close();
};

<template>
  <Button @onClick={{open}}>Commands</Button>

  {{#if isOpen.value}}
    <FloatingWindow
      @title="Commands"
      @decorations={{false}}
      @onClose={{close}}
      class="search-palette"
    >
      <Search
        @autofocus={{true}}
        @label="Find a command"
        @items={{(results)}}
        @onQueryChange={{setQuery}}
        @onSelect={{run}}
      />
    </FloatingWindow>
  {{/if}}

  <p>Last command: {{ran.value}}</p>

  <style>
    .search-palette {
      --window-width: 32rem;
    }

    .search-palette .nvp__search {
      --search-max-height: 20rem;
    }
  </style>
</template>
```

## Links

An item with an `href` is a link. A click with a modifier key opens it in a new tab, and does not call `@onSelect`.

```gjs live preview no-shadow
import { Search } from "nvp.ui/search";

const PAGES = [
  {
    label: "Tile Tree",
    description: "Tiles of windows",
    href: "/Docs/4-tiling/tile-tree",
  },
  { label: "Dialog", description: "A modal dialog", href: "/Docs/10-overlays/dialog" },
  { label: "Keys", description: "Keyboard keys and shortcuts", href: "/Docs/8-data-display/keys" },
];

<template>
  <div class="search-links">
    <Search @label="Go to a page" @items={{PAGES}} />
  </div>

  <style>
    .search-links {
      max-width: 24rem;
    }
  </style>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

Search needs [tabster](/Docs/1-get-started/intro#set-up) for the arrow keys.

## Accessibility

- The field is a combobox with a listbox, named by `@label`.
- Focus stays in the field. The arrow keys and the pointer move the active option (`aria-activedescendant`).
- Enter picks the active option, or the first one if none is active.
- The number of results is a `role="status"`, so screen readers announce it when it changes.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/search"
    @name="SearchSignature"
  />
</template>
```

### SearchItem

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs @package="." @module="declarations/components/search/item" @name="SearchItem" />
</template>
```

### State Attributes

|          key           | element                 | description                                     |
| :--------------------: | :---------------------- | :---------------------------------------------- |
| `[data-active="true"]` | `.nvp__search__result`  | the active option                               |
|     `[data-empty]`     | `.nvp__search__results` | present when there are no items. Hides the list |

### CSS Variables

|           variable            | description                                                       |
| :---------------------------: | :---------------------------------------------------------------- |
|     `--search-max-height`     | the maximum height, after which the results scroll. Default: none |
|    `--search-active-color`    | the background of the active option                               |
|  `--search-field-background`  | the background of the field                                       |
| `--search-field-border-color` | the border color of the field                                     |
