# Table

A styled data table on top of [`@universal-ember/table`](https://github.com/universal-ember/table), which supplies the accessible structure, the column and row model, and the plugins. Columns are configuration, and rows come from data. The header row stays in view while the page scrolls. Long cell content wraps, so the table never scrolls sideways.

The table follows the [Tabular Data](/Docs/1-get-started/tabular-data) conventions. The data endpoint sorts, filters, and pages. The URL holds that state, and the table only shows it and links to the next state.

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

Each column is a [`TableColumn`](#tablecolumn): a `@universal-ember/table` column config, plus how nvp.ui lays it out. A `Cell` component renders a cell that needs markup, and receives the arguments in [`CellSignature`](#cellsignature).

## Sorting

The `sort` query param holds the sort, in the {json:api} syntax: `?sort=count` is ascending, `?sort=-count` is descending. Each sortable header is a link that sets `sort` for its column: ascending first, then it toggles. The link keeps every other query param, so the current page stays. The header carries `aria-sort`, from the `DataSorting` plugin.

The table does not sort the rows. The app passes `sort` to the endpoint, which sorts. Only columns that the endpoint can sort by opt in with `sortable: true`. See [Tabular Data](/Docs/1-get-started/tabular-data#loading-the-data) to load the data.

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

Drag the edge between two headers to change the width of the columns. Touch works the same way, and on a device with a touch screen the edge is a larger target. With a focused edge, the left and right arrow keys do the same. The table stays as wide as its container, so a column grows only by taking width from the columns after it, and it stops at 64px.

Columns opt in with `resizable: true`. An edge is resizable if the columns on both sides opt in. Here, the Actions column does not opt in, so the Added column has no edge.

A table with a resizable column starts with equal column widths, because its widths no longer come from the cell content. So the widths stay the same when the rows change, for example after a sort. Widths are not in the URL. They reset when the table renders again.

A `width` in pixels gives a column a fixed width, and the other columns share the rest. On a resizable column, the `width` is the width it starts at. Here, the Actions column keeps 96px.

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

The app chooses which columns to show, and passes a new `@columns` array. Keep one object for each column, and pass a subset of those objects. The table keeps the cells of a column for as long as its object is the same, so a change renders only the columns that it adds.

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

With no data, the rows are not rendered and the `empty` block takes their place. The header stays, so the columns are still visible.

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

The sort is not an argument. It comes from the `sort` query param.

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
