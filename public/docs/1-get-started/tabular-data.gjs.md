# Tabular Data

Every list of records that a user reads supports sort, filter, and page. This is a base requirement of the data endpoint, as accessibility is a base requirement of the UI. A collection that cannot sort, filter, or page is not finished.

[Table](/Docs/7-data-display/table) and [Pagination](/Docs/4-navigation/pagination) depend on these conventions. They have no options to do it another way.

## Query params

The endpoint and the app URL use the same query params, with no brackets. The app passes them to the endpoint unchanged.

| Param    | Example               |                                                              |
| -------- | --------------------- | ------------------------------------------------------------ |
| `sort`   | `sort=-created,title` | comma separated fields, `-` for descending, as in {json:api} |
| `page`   | `page=2`              | the page, counted from 1; the server sets the page size      |
| a filter | `status=active`       | one param per field, named after the field                   |

The [{json:api} `sort` syntax](https://jsonapi.org/format/#fetching-sorting) is the sort format.

The response tells the client how many pages there are, for example in `meta.totalPages`. Without the total, the UI cannot render the last page link.

The server does the work. The client never sorts, filters, or pages a full collection in memory, because the full collection does not fit on the client as the data grows.

## Loading the data

The app URL holds the state, so a user can reload, share, or go back and get the same view. The components write the params with plain links. A [WarpDrive](https://warp-drive.io) `<Request>` reads them and sends them to the endpoint. WarpDrive caches each response, so a sort or page that the user already saw shows at once, and it can refresh the list after a change.

A builder turns the params into the request:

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

The component reads the params from the URL with `qp`, and gives the response to the [Table](/Docs/7-data-display/table) and [Pagination](/Docs/4-navigation/pagination):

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

`cacheOptions.types` lets the store mark the list as stale when the app creates or deletes a `link`. Then `@autorefresh` loads the list again, and the current rows stay on the screen until the new response arrives.

The route declares the params, so that the router keeps them in the URL. The route loads no data, so the params need no `refreshModel`:

```ts
import Route from "@ember/routing/route";

export default class LinksRoute extends Route {
  queryParams = { sort: {}, page: {}, status: {} };
}
```

The route needs no controller. Ember makes one for query params declared only on the route.

<details>
<summary>Loading the data in the route, without WarpDrive</summary>

A route can send the params to the endpoint with `fetch`. With `refreshModel`, each param change runs `model` again. Nothing caches the response, so going back to a page sends the request again.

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

Anchor clicks must reach the router. `properLinks` from ember-primitives does that for every anchor in the app:

```ts
import EmberRouter from "@ember/routing/router";
import { properLinks } from "ember-primitives/proper-links";

@properLinks
export default class Router extends EmberRouter {}
```

## Rules the components follow

- A link never removes a query param. It sets its own param and keeps every other param, including ones that other parts of the UI own.
- A sort change keeps the current page. The first page link is always there.
- A column sorts only if it opts in with `sortable: true`, because the endpoint decides which fields it can sort by.
- A header sorts by one column: ascending first, then it toggles between ascending and descending.
