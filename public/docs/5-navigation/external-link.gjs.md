# ExternalLink

A link that opens in a new tab.

It always has `target="_blank"` and `rel="noreferrer noopener"`.

The underline is always visible, so that the link does not rely on color alone.
Where the context already marks the text as a link, such as in a nav bar, you can remove it:

```css
.my-header .nvp__external-link {
  text-decoration-line: none;
}
```

```gjs live preview
import { ExternalLink } from "nvp.ui/external-link";

<template>
  <ExternalLink href="https://github.com/universal-ember/preem">
    Visit GitHub
  </ExternalLink>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/external-link"
    @name="Signature"
  />
</template>
```

### State Attributes

none

### Styling

Public selectors:

|                 key                 | description                          |
| :---------------------------------: | :----------------------------------- |
|        `.nvp__external-link`        | the `<a>`                            |
| `.nvp__external-link__link-content` | the wrapper around the block content |
