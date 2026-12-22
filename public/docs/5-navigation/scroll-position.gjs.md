# Scroll position

By default, a single-page app keeps the scroll position when the page changes.

[`scrollRestoration`](https://ember-primitives.pages.dev/4-routing/scroll-restoration) from ember-primitives sets it as a browser would:

- A new page starts at the top.
- A link with a hash scrolls to that element.
- Back and forward restore the position.
- A change to only the query params does not scroll.

## Set up

Apply `@scrollRestoration` to your router, with `@properLinks`, which routes plain `<a>` clicks through the router.

```ts
import EmberRouter from "@ember/routing/router";
import { properLinks } from "ember-primitives/proper-links";
import { scrollRestoration } from "ember-primitives/scroll-restoration";
import { applicationShellScrollElement } from "nvp.ui/application-shell";

@properLinks
@scrollRestoration({ element: applicationShellScrollElement })
export default class Router extends EmberRouter {}
```

## The scroll element

[`ApplicationShell`](/Docs/3-layout/application-shell) scrolls its content pane, not the document, so pass `applicationShellScrollElement` as `element`.
Without `ApplicationShell`, omit `element`.

## Pages that load after the transition

If a page renders a loading state first, it can be too short to scroll to the saved position.
Set `manual: true`, and render `{{restoreScroll}}` after the content loads. Pass it the content, so that it runs again when the content changes.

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
