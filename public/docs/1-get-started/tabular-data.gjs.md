# Tabular Data

Any list of records that people read should be able to be sorted, filtered, and paged. This is a base requirement of the data endpoint, in the same way that accessibility is a base requirement of the UI. If a collection can't do all three, it isn't done yet.

[Table](/Docs/8-data-display/table) and [Pagination](/Docs/5-navigation/pagination) are built on these conventions, and don't have options for doing it another way.

## Query params

The endpoint and the app's URL use the same query params (without brackets), so the app can pass them along to the endpoint unchanged.

| Param    | Example               |                                                              |
| -------- | --------------------- | ------------------------------------------------------------ |
| `sort`   | `sort=-created,title` | comma separated fields, `-` for descending, as in {json:api} |
| `page`   | `page=2`              | the page, counted from 1; the server sets the page size      |
| a filter | `status=active`       | one param per field, named after the field                   |

Sorting uses the [{json:api} `sort` syntax](https://jsonapi.org/format/#fetching-sorting).

The response needs to say how many pages there are, for example in `meta.totalPages`. Without the total, there is no way to render a link to the last page.

All of the work happens on the server. The client never sorts, filters, or pages a full collection in memory, because as the data grows, the full collection stops fitting on the client.

## Loading the data

The URL holds the state, so reloading, sharing a link, and going back all give you the same view. The components write the params with plain links, and a [WarpDrive](https://warp-drive.io) `<Request>` reads them and sends them to the endpoint. WarpDrive also caches each response, so a page or sort that someone has already seen shows up immediately, and the list can be refreshed after a change.

A builder turns the params into a request:

```ts
import type { RequestInfo } from "@warp-drive/core/types/request";
import { buildQueryParams, filterEmpty } from "@warp-drive/utilities";

interface LinksQuery {
  sort?: string;
  page?: string;
  status?: string;
}

export function queryLinks(query: LinksQuery): RequestInfo {
  const params = buildQueryParams(filterEmpty(query));

  return {
    url: params ? `/api/links?${params}` : "/api/links",
    method: "GET",
    op: "query",
    cacheOptions: { types: ["link"] },
  };
}
```

The component reads the params from the URL with `qp`, and passes the response to the [Table](/Docs/8-data-display/table) and [Pagination](/Docs/5-navigation/pagination):

```gjs
import { Request } from "@warp-drive/ember";
import { qp } from "ember-primitives/qp";
import { Pagination } from "nvp.ui/pagination";
import { Table } from "nvp.ui/table";
import { queryLinks } from "../builders/links.ts";

const columns = [
  { key: "title", name: "Title", sortable: true },
  { key: "created", name: "Created", sortable: true },
];

<template>
  <Request
    @query={{queryLinks (hash sort=(qp "sort") page=(qp "page") status=(qp "status"))}}
    @autorefresh={{true}}
    @autorefreshBehavior="refresh"
  >
    <:loading>Loading links...</:loading>

    <:content as |result|>
      <Table @caption="Links" @columns={{columns}} @data={{result.data}} />
      <Pagination @totalPages={{result.meta.totalPages}} />
    </:content>

    <:error as |error|>{{error.message}}</:error>
  </Request>
</template>
```

`cacheOptions.types` is how the store knows to mark the list as stale when the app creates or deletes a `link`. `@autorefresh` then loads the list again, and the current rows stay on screen until the new response arrives.

The route declares the params, so that the router keeps them in the URL. Since the route doesn't load any data, the params don't need `refreshModel`:

```ts
import Route from "@ember/routing/route";

export default class LinksRoute extends Route {
  queryParams = { sort: {}, page: {}, status: {} };
}
```

There's no need for a controller. Ember makes one for you when query params are only declared on the route.

<details>
<summary>Loading the data in the route, without WarpDrive</summary>

A route can also send the params to the endpoint with `fetch`, and with `refreshModel`, each param change runs `model` again. The downside is that nothing caches the response, so going back to a page sends the request again.

```ts
import Route from "@ember/routing/route";

export default class LinksRoute extends Route {
  queryParams = {
    sort: { refreshModel: true },
    page: { refreshModel: true },
    status: { refreshModel: true },
  };

  model(params: Record<string, string | undefined>) {
    const query = new URLSearchParams();

    for (const [name, value] of Object.entries(params)) {
      if (value) query.set(name, value);
    }

    return fetch(`/api/links?${query}`).then((response) => response.json());
  }
}
```

</details>

Clicks on anchors need to reach the router. `properLinks` from ember-primitives does that for every anchor in the app:

```ts
import EmberRouter from "@ember/routing/router";
import { properLinks } from "ember-primitives/proper-links";

@properLinks
export default class Router extends EmberRouter {}
```

## Rules the components follow

- A link never removes a query param. It sets its own and keeps all the others, including ones owned by other parts of the UI.
- Changing the sort keeps the current page. The link to the first page is always there if you need it.
- Columns only sort if they opt in with `sortable: true`, because the endpoint decides which fields it can sort by.
- A header sorts by one column: ascending first, and then it toggles between ascending and descending.
