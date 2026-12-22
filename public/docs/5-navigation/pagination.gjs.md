# Pagination

Links to the first, previous, next, and last page, and a row of page numbers.

The current page comes from the `page` query param, as described in [Tabular Data](/Docs/1-get-started/tabular-data). Each link changes only that param.

The links keep their positions as the page changes. The row shows up to five page numbers.

```gjs live preview no-shadow
import { Pagination } from "nvp.ui/pagination";
import { qp } from "ember-primitives/qp";

const current = (page) => Number(page ?? 1);

<template>
  <p>Page {{current (qp "page")}} of 12</p>
  <Pagination @totalPages={{12}} />
</template>
```

## Setup

See [Tabular Data](/Docs/1-get-started/tabular-data) for each step:

- Add `properLinks` from ember-primitives, so that clicks go through the router.
- Declare `page` in the `queryParams` of the route.
- Read `page` in the request for the data.

Pass the total from the response:

```gjs
<Pagination @totalPages={{@model.meta.totalPages}} />
```

In a table, use the `:footer` block:

```gjs
<Table @caption="Links" @columns={{columns}} @data={{@model.data}}>
  <:footer><Pagination @totalPages={{@model.meta.totalPages}} /></:footer>
</Table>
```

## API Reference

### Arguments

| Argument      | Type     |                          |
| ------------- | -------- | ------------------------ |
| `@totalPages` | `number` | how many pages there are |

If the `page` query param is out of range, the nearest page is current. The `<nav>` is named "Pagination". To change the name, set `aria-label`.

### `pageSlots(page, totalPages, count)`

Returns the page numbers that the component shows: up to `count` consecutive pages around the current one.

### Classes & Attributes

| Selector                |                                                                 |
| ----------------------- | --------------------------------------------------------------- |
| `[data-rel="first"]`    | the first page link                                             |
| `[data-rel="prev"]`     | the previous page link                                          |
| `[data-rel="next"]`     | the next page link                                              |
| `[data-rel="last"]`     | the last page link                                              |
| `[data-page]`           | a page number link. The value is the number                     |
| `[aria-current="page"]` | the link to the current page                                    |
| `[aria-disabled]`       | a link with nowhere to go, such as "previous" on the first page |

## Installation

```bash
pnpm add nvp.ui
```
