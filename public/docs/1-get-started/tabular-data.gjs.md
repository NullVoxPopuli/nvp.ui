# Tabular Data

[Table](/Docs/8-data-display/table) and [Pagination](/Docs/5-navigation/pagination) expect the data endpoint to sort, filter, and page. They have no client-side mode.

## Query params

The app URL and the endpoint use the same query params. The app passes them on unchanged.

| Param    | Example               |                                                                                                              |
| -------- | --------------------- | ------------------------------------------------------------------------------------------------------------ |
| `sort`   | `sort=-created,title` | comma-separated fields, `-` for descending, as in [{json:api}](https://jsonapi.org/format/#fetching-sorting) |
| `page`   | `page=2`              | the page number, from 1; the server sets the page size                                                       |
| a filter | `status=active`       | one param per field, named after the field                                                                   |

The response must include the number of pages, for example in `meta.totalPages`. Pagination needs it to link to the last page.

## Loading the data

The components change the URL with plain links, so reload, share, and back all keep the view. A [WarpDrive](https://warp-drive.io) `<Request>` reads the params and sends them to the endpoint. WarpDrive caches the responses.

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

The component reads the params with `qp`, and passes the response to the [Table](/Docs/8-data-display/table) and [Pagination](/Docs/5-navigation/pagination):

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

`cacheOptions.types` marks the list as stale when the app creates or deletes a `link`. `@autorefresh` then reloads it, and keeps the current rows visible until the response arrives.

Declare the params on the route, so that the router keeps them in the URL. The route does not load the data, so it needs no `refreshModel`, and no controller:

```ts
import Route from "@ember/routing/route";

export default class LinksRoute extends Route {
  queryParams = { sort: {}, page: {}, status: {} };
}
```

<details>
<summary>Loading the data in the route, without WarpDrive</summary>

With `refreshModel`, each param change runs `model` again. Nothing caches the responses, so going back to a page sends the request again.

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

The links are plain anchors. `properLinks` from ember-primitives routes their clicks through the router:

```ts
import EmberRouter from "@ember/routing/router";
import { properLinks } from "ember-primitives/proper-links";

@properLinks
export default class Router extends EmberRouter {}
```

## Link behavior

- A link sets its own param and keeps all others, so a sort change stays on the current page.
- Only columns with `sortable: true` have sort links.
- The table sorts by one column at a time. The first click sorts ascending, and later clicks reverse the order.
