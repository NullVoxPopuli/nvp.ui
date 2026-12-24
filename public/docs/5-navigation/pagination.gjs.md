# Pagination

Links to the first, previous, next, and last pages, with a row of page numbers in the middle. The current page is marked with `aria-current`.

Pagination follows the [Tabular Data](/Docs/1-get-started/tabular-data) conventions. The `page` query param is the current page, counted from 1, and the component reads it from the URL, so all you need to pass is the total.

The links are plain anchors, and the router handles the clicks. Each href is the current URL with `page` set, so all the other query params are kept.

The links never move around. The first, previous, next, and last links are always there, and just don't go anywhere when you're already at that end. The five page numbers slide along with the current page, but there are never more or fewer of them.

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

The app needs three things, which are all covered in [Tabular Data](/Docs/1-get-started/tabular-data):

- `properLinks` from ember-primitives, so that anchor clicks reach the router
- `page` declared in the `queryParams` of the route, so that the router keeps it in the URL
- a request that reads `page`, as in [Tabular Data](/Docs/1-get-started/tabular-data#loading-the-data), so that a page change loads the new page from the endpoint

The endpoint returns the total, and the template passes it along:

```gjs
<Pagination @totalPages={{@model.meta.totalPages}} />
```

In a table, the pagination goes in the `:footer` block:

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

The current page isn't an argument, because it comes from the `page` query param. If the value isn't a page in the collection, the nearest page is shown as the current one. The accessible name of the `<nav>` is "Pagination", which you can change by setting `aria-label` on the component.

### `pageSlots(page, totalPages, count)`

The page numbers that the component shows: `count` consecutive pages around the current one, clamped to the collection.

### Classes & Attributes

| Selector                |                                                   |
| ----------------------- | ------------------------------------------------- |
| `[data-rel="first"]`    | the first link, without an href on the first page |
| `[data-rel="prev"]`     | the previous link, likewise                       |
| `[data-rel="next"]`     | the next link, without an href on the last page   |
| `[data-rel="last"]`     | the last link, likewise                           |
| `[data-page]`           | a page link, with the page number                 |
| `[aria-current="page"]` | the current page's link                           |
| `[aria-disabled]`       | an edge link that goes nowhere                    |

## Installation

```bash
pnpm add nvp.ui
```
