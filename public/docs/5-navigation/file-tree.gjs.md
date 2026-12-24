# FileTree

Shows the files of a project, with folders.

Folders come from the `/` in a path, so `src/app.gjs` is `app.gjs` in the `src` folder. A folder with nothing but another folder in it is combined into one row, like `src/lib`.
If the tree has a height, the list of files scrolls.

Each `@on…` argument adds the action that goes with it.

Files in `@files` can be either a path, or a [`FileTreeInfo`](#filetreeinfo) object. Files with `pinned: true` are listed first, and can't be renamed or deleted.

```gjs live preview no-shadow
import { FileTree } from "nvp.ui/file-tree";
import { tracked } from "@glimmer/tracking";
import { trackedArray } from "@ember/reactive/collections";

<template>
  <div class="file-tree-demo">
    <FileTree
      @files={{files}}
      @current={{current.value}}
      @newFileName="component.gjs"
      @onOpen={{open}}
      @onAdd={{add}}
      @onRename={{rename}}
      @onRemove={{remove}}
      @onImport={{importFiles}}
    >
      <:badge as |path|>
        {{#if (eq path "index.gjs")}}
          <span class="file-tree-demo__badge">entry</span>
        {{/if}}
      </:badge>
      <:footer>Drop files here to add them.</:footer>
    </FileTree>
  </div>

  <style>
    .file-tree-demo {
      max-width: 16rem;
      height: 20rem;
      border: 1px solid var(--border-color);
      border-radius: var(--radius);
    }

    .file-tree-demo .nvp__file-tree {
      height: 100%;
    }

    .file-tree-demo__badge {
      padding: 0 0.25rem;
      border-radius: var(--radius);
      background: color-mix(in oklab, var(--color-text) 15%, transparent);
      font-size: 0.6875rem;
    }
  </style>
</template>

const files = trackedArray([
  { path: "index.gjs", pinned: true },
  "src/app.gjs",
  "src/lib/format.js",
  "README.md",
]);
const current = tracked("index.gjs");

function taken(name) {
  return files.some((file) => (file.path ?? file) === name)
    ? `${name} is already in the project`
    : undefined;
}

function open(path) {
  current.value = path;
}

function add(name) {
  if (!name) return "Type a name";
  if (taken(name)) return taken(name);

  files.push(name);
  current.value = name;
}

function rename(from, to) {
  if (taken(to)) return taken(to);

  files[files.indexOf(from)] = to;
  if (current.value === from) current.value = to;
}

function remove(path) {
  files.splice(files.indexOf(path), 1);
  if (current.value === path) current.value = "index.gjs";
}

function importFiles(picked) {
  const problems = [];

  for (const file of picked) {
    if (taken(file.name)) problems.push(taken(file.name));
    else files.push(file.name);
  }

  return problems.join(" ") || undefined;
}
```

## Only to open files

With only `@onOpen`, there aren't any action buttons.

```gjs live preview no-shadow
import { FileTree } from "nvp.ui/file-tree";
import { tracked } from "@glimmer/tracking";

<template>
  <div style="max-width: 16rem">
    <FileTree @label="Project" @files={{files}} @current={{current.value}} @onOpen={{open}} />
  </div>
</template>

const files = [
  "app/router.ts",
  "app/routes/index.gts",
  "app/templates/application.gts",
  "package.json",
];
const current = tracked("package.json");

function open(path) {
  current.value = path;
}
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The tree is a `<nav>`, named by `@label`.
- Each file is a button, and the current file has `aria-current="true"`.
- Each folder is a button with `aria-expanded`.
- The list is one tab stop. Tab goes to the row that had the focus last, or to the current file. This needs [Tabster](/Docs/1-get-started/intro#set-up).
- `ArrowUp` and `ArrowDown` move between rows, and `ArrowLeft` and `ArrowRight` move between the buttons of a row.
- On a folder, `ArrowRight` opens it and `ArrowLeft` closes it. On a file or a closed folder, `ArrowLeft` goes to the parent folder.
- The rename and delete buttons show on hover and on focus. On touch screens, they're always visible.
- Delete asks for confirmation first, with `InlineConfirmButton`.
- `Escape` closes the name field without changing anything. Problems from `@onAdd` or `@onRename` are shown in an alert, which is linked to the field with `aria-describedby`.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/file-tree/component"
    @name="Signature"
  />
</template>
```

### FileTreeInfo

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs @package="." @module="declarations/components/file-tree/entries" @name="FileTreeInfo" />
</template>
```

### State Attributes

| key                     | description                                     |
| :---------------------- | :---------------------------------------------- |
| `[data-drop-target]`    | on the `<nav>`, present while files are over it |
| `[aria-current="true"]` | on the button of the current file               |
| `[aria-expanded]`       | on the button of each folder                    |

### Styling

| CSS variable                     | default               |
| :------------------------------- | :-------------------- |
| `--file-tree-muted-color`        | `--color-text` at 65% |
| `--file-tree-hover-background`   | `--color-text` at 8%  |
| `--file-tree-current-background` | `--color-text` at 12% |
| `--file-tree-current-marker`     | `--color-primary`     |
| `--file-tree-drop-color`         | `--color-primary`     |
| `--file-tree-indent`             | `0.75rem`             |
| `--file-tree-row-height`         | `1.75rem`             |
| `--file-tree-action-size`        | `1.375rem`            |
| `--file-tree-padding-x`          | `--padding-3`         |
