# Scroll position

In a single-page app, a new page keeps the scroll position of the previous page.
On a phone, a link at the bottom of a long page opens the next page in its middle.
Back does not return to where you were.

[`scrollRestoration`](https://ember-primitives.pages.dev/4-routing/scroll-restoration) from ember-primitives fixes this:

- a new page starts at the top
- a link with a hash, such as `/Docs/3-layout/header#api-reference`, scrolls to that heading
- back and forward return to where the page was
- a change to only the query params, such as a table sort, does not scroll

These docs use it. Scroll down, open another page, then press back.

## Set up

Apply `@scrollRestoration` to your router, next to `@properLinks`.

```ts
import EmberRouter from "@ember/routing/router";
import { properLinks } from "ember-primitives/proper-links";
import { scrollRestoration } from "ember-primitives/scroll-restoration";
import { applicationShellScrollElement } from "nvp.ui/application-shell";

@properLinks
@scrollRestoration({ element: applicationShellScrollElement })
export default class Router extends EmberRouter {}
```

`@properLinks` makes plain `<a>` tags navigate in the app, and keeps the hash of a link.
`@scrollRestoration` then sets the scroll position.

## The scroll element

[`ApplicationShell`](/Docs/3-layout/application-shell) scrolls its content pane, not the document, so that the header and the sidebar stick.
Pass `applicationShellScrollElement` as `element`, or the scroll position of the document changes and the page does not move.

Without `ApplicationShell`, leave out `element`. The document scrolls by default.

## Pages that load after the transition

If a page shows a loading state first, the saved position can be further down than the loading state.
Set `manual: true`, and render `{{restoreScroll}}` after the content loads.
Pass the content, so that the position is applied again when the content changes.

```ts
@properLinks
@scrollRestoration({ manual: true, element: applicationShellScrollElement })
export default class Router extends EmberRouter {}
```

```gjs
import { restoreScroll } from "ember-primitives/scroll-restoration";

<template>
  {{#if @model.content}}
    <@model.content />
    {{restoreScroll @model.content}}
  {{else}}
    Loading&hellip;
  {{/if}}
</template>
```

These docs load each page with kolay, so they use `manual: true`.

## API Reference

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs
    @package="."
    @module="declarations/components/application-shell-scroll"
    @name="applicationShellScrollElement"
  />
</template>
```
