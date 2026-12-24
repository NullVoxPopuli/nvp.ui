# Table

A styled table on top of [`@universal-ember/table`](https://github.com/universal-ember/table), which provides the accessible structure, the column and row model, and the plugins. You configure the columns, and the rows come from your data. The header row stays in view while the page scrolls, and long content wraps, so the table never scrolls sideways.

The table follows the [Tabular Data](/Docs/1-get-started/tabular-data) conventions, which means that the endpoint does the sorting, filtering, and paging, and the URL holds that state. The table only shows the current state, and links to the next one.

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

Each column is a [`TableColumn`](#tablecolumn), which is a `@universal-ember/table` column config, plus some layout options from nvp.ui. If a cell needs markup, give the column a `Cell` component, which receives the arguments in [`CellSignature`](#cellsignature).

## Sorting

The `sort` query param holds the sort, using the {json:api} syntax: `?sort=count` is ascending, and `?sort=-count` is descending. Each sortable header is a link that sets `sort` for its column, ascending first, and then toggling. The link keeps all the other query params, so you stay on the same page. The `DataSorting` plugin provides the `aria-sort` on the header.

The table doesn't sort the rows itself. Your app passes `sort` to the endpoint, and the endpoint sorts, so only the columns that the endpoint can sort by should opt in with `sortable: true`. [Tabular Data](/Docs/1-get-started/tabular-data#loading-the-data) has more about how to load the data.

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

Drag the edge between two headers to change the width of the columns. This also works with touch (where the edge is a larger target), and with the left and right arrow keys when an edge has the focus. The table is always as wide as its container, so a column can only grow by taking width from the columns after it, and those stop shrinking at 64px.

Columns opt in with `resizable: true`, and an edge can only be dragged if the columns on both sides of it have opted in. In this demo, the Actions column hasn't, so there's no edge after the Added column.

When any column is resizable, all the columns start out at equal widths, because the widths no longer come from the cell content. This also means that the widths don't change when the rows do, like after sorting. Widths aren't stored in the URL, and reset when the table is rendered again.

A `width` in pixels gives a column a fixed width, and the other columns share the rest. If the column is resizable, the `width` is only where it starts. Here, the Actions column stays at 96px.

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

Your app chooses which columns to show, by passing a new `@columns` array. Keep one object around for each column, and pass a subset of those same objects, because the table keeps a column's cells for as long as its object is the same. That way, a change only renders the columns that were added.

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

Without any data, the `empty` block renders in place of the rows. The header stays, so you can still see which columns there are.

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

There's no argument for the sort, because it comes from the `sort` query param.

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
