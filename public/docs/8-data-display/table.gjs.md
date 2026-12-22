# Table

A styled data table, built on [`@universal-ember/table`](https://github.com/universal-ember/table). The header sticks to the top while the page scrolls. Long content wraps, so the table does not scroll sideways.

The table does not sort, filter, or page the rows. Your endpoint does, from query params. See [Tabular Data](/Docs/1-get-started/tabular-data).

```gjs live preview no-shadow
import { Table } from "nvp.ui/table";
import { Button } from "nvp.ui/button";

const fruit = [
  { name: "Apple", count: 3, added: "Aug 1, 2026" },
  { name: "Banana", count: 12, added: "Aug 9, 2026" },
  { name: "Cherry", count: 140, added: "Sep 2, 2026" },
];

const Actions = <template>
  <Button>Edit</Button>
  <Button @variant="danger">Delete</Button>
</template>;

const columns = [
  { key: "name", name: "Name" },
  { key: "count", name: "Count", align: "end" },
  { key: "added", name: "Added", nowrap: true },
  { key: "actions", name: "Actions", align: "end", Cell: Actions },
];

<template>
  <Table @caption="Fruit in stock" @columns={{columns}} @data={{fruit}}>
    <:footer>3 of 3 shown</:footer>
  </Table>
</template>
```

## Columns

Each column is a [`TableColumn`](#tablecolumn): a `@universal-ember/table` column config, plus layout options. For a cell with markup, set `Cell` to a component that takes [`CellSignature`](#cellsignature).

## Sorting

Set `sortable: true` on each column that the endpoint can sort by. Its header becomes a link that sets the `sort` query param: ascending first, then the reverse on each click. See [Loading the data](/Docs/1-get-started/tabular-data#loading-the-data).

```gjs live preview no-shadow
import { Table } from "nvp.ui/table";
import { qp } from "ember-primitives/qp";

const fruit = [
  { name: "Apple", count: 3 },
  { name: "Banana", count: 12 },
  { name: "Cherry", count: 140 },
];

const columns = [
  { key: "name", name: "Name", sortable: true },
  { key: "count", name: "Count", align: "end", sortable: true },
];

/** A real endpoint sorts. This demo has no endpoint. */
function sorted(sort) {
  if (!sort) return fruit;

  const key = sort.replace(/^-/, "");
  const result = fruit.slice().sort((a, b) => (a[key] < b[key] ? -1 : a[key] > b[key] ? 1 : 0));

  return sort.startsWith("-") ? result.reverse() : result;
}

<template><Table @caption="Fruit" @columns={{columns}} @data={{sorted (qp "sort")}} /></template>
```

## Resizing

Set `resizable: true` on columns to resize them by dragging the edge between their headers. The edge also takes focus, and moves with the left and right arrow keys. Both columns next to an edge must be resizable.

- The table keeps its width, so a column takes space from the columns after it. The minimum column width is 64px.
- A table with a resizable column starts with equal column widths, not widths based on the content.
- Widths are not saved. They reset when the table renders again.

`width` sets the width of a column in pixels, or the initial width of a resizable one. Here, the Actions column stays at 96px.

```gjs live preview no-shadow
import { Table } from "nvp.ui/table";
import { Button } from "nvp.ui/button";

const fruit = [
  { name: "Apple", notes: "Keeps for months in a cold room", added: "Aug 1, 2026" },
  { name: "Banana", notes: "Ripens quickly next to other fruit", added: "Aug 9, 2026" },
  { name: "Cherry", notes: "Short season", added: "Sep 2, 2026" },
];

const Actions = <template>
  <Button>Edit</Button>
</template>;

const columns = [
  { key: "name", name: "Name", resizable: true },
  { key: "notes", name: "Notes", resizable: true },
  { key: "added", name: "Added", nowrap: true, resizable: true },
  { key: "actions", name: "Actions", align: "end", width: 96, Cell: Actions },
];

<template><Table @caption="Fruit notes" @columns={{columns}} @data={{fruit}} /></template>
```

## Configurable columns

To show or hide columns, pass a new `@columns` array. Reuse the same column objects, so that only the added columns render.

```gjs live preview no-shadow
import { trackedSet } from "@ember/reactive/collections";

import { Table } from "nvp.ui/table";
import { ToggleButton } from "nvp.ui/toggle-button";

const fruit = [
  { name: "Apple", count: 3, color: "Red", origin: "Washington", added: "Aug 1, 2026" },
  { name: "Banana", count: 12, color: "Yellow", origin: "Ecuador", added: "Aug 9, 2026" },
  { name: "Cherry", count: 140, color: "Red", origin: "Michigan", added: "Sep 2, 2026" },
];

const ALL = [
  { key: "name", name: "Name" },
  { key: "count", name: "Count", align: "end" },
  { key: "color", name: "Color" },
  { key: "origin", name: "Origin" },
  { key: "added", name: "Added", nowrap: true },
];

const hidden = trackedSet(["origin"]);

function toggle(column) {
  if (hidden.has(column.key)) {
    hidden.delete(column.key);
  } else {
    hidden.add(column.key);
  }
}

const isShown = (column) => !hidden.has(column.key);
const shown = () => ALL.filter(isShown);

<template>
  <div class="column-toggles">
    {{#each ALL as |column|}}
      <ToggleButton @pressed={{isShown column}} @onClick={{fn toggle column}}>
        {{column.name}}
      </ToggleButton>
    {{/each}}
  </div>

  <Table @caption="Fruit" @columns={{(shown)}} @data={{fruit}} />

  <style>
    .column-toggles {
      display: flex;
      flex-wrap: wrap;
      gap: var(--gap-2);
    }
  </style>
</template>
```

## Empty

With no data, the `empty` block renders in place of the rows. The header stays visible.

```gjs live preview no-shadow
import { Table } from "nvp.ui/table";

const columns = [
  { key: "name", name: "Name" },
  { key: "count", name: "Count" },
];
const none = [];

<template>
  <Table @caption="Fruit" @columns={{columns}} @data={{none}}>
    <:empty>No fruit yet. Add some above.</:empty>
  </Table>
</template>
```

## API Reference

### Table

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/table" @name="Signature" />
</template>
```

The sort order is not an argument. It comes from the `sort` query param.

### TableColumn

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs @package="." @module="declarations/components/table" @name="TableColumn" />
</template>
```

### Align

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template><APIDocs @package="." @module="declarations/components/table" @name="Align" /></template>
```

### CellSignature

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs @package="." @module="declarations/components/table" @name="CellSignature" />
</template>
```

### CSS API

| Variable                 |                         |
| ------------------------ | ----------------------- |
| `--table-cell-padding-y` | vertical cell padding   |
| `--table-cell-padding-x` | horizontal cell padding |
| `--table-border-color`   | row separator color     |
| `--table-header-color`   | header text color       |
| `--table-hover-color`    | row background on hover |

## Installation

```bash
pnpm add nvp.ui
```
