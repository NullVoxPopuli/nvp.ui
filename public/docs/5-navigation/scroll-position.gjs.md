# Scroll position

In a single-page app, navigating to a new page keeps the scroll position of the previous page. So on a phone, clicking a link at the bottom of a long page puts you in the middle of the next page, and going back doesn't return you to where you were.

[`scrollRestoration`](https://ember-primitives.pages.dev/4-routing/scroll-restoration) from ember-primitives fixes this:

- new pages start at the top
- links with a hash, such as `/Docs/3-layout/header#api-reference`, scroll to that heading
- back and forward return to where the page was
- changes to only the query params, such as sorting a table, don't scroll

These docs use it, so you can try it out by scrolling down, opening another page, and then going back.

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

`@properLinks` is what lets plain `<a>` tags navigate within the app, and keeps the hash of a link. `@scrollRestoration` then sets the scroll position.

## The scroll element

[`ApplicationShell`](/Docs/3-layout/application-shell) scrolls its content pane instead of the document, so that the header and the sidebar can stick.
This means you need to pass `applicationShellScrollElement` as the `element`. Otherwise, it's the document's scroll position that changes, and the page doesn't move.

Without `ApplicationShell`, leave out `element`, because scrolling the document is the default.

## Pages that load after the transition

If a page shows a loading state first, the saved position may be further down than the loading state is tall.
In this case, set `manual: true`, and render `{{restoreScroll}}` after the content loads. Pass it the content, so that the position is applied again when the content changes.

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
