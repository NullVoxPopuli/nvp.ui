# Logos

Material Symbols has no brand logos, so nvp.ui has the logos that its users need most.
Each logo is as tall as the text and has the text color.

```gjs live preview no-shadow
import { EmberLogo } from "nvp.ui/ember-logo";
import { GitHubLogo } from "nvp.ui/github-logo";

<template>
  <p style="font-size: 2.5rem">
    <EmberLogo />
    <GitHubLogo />
  </p>
</template>
```

## Names for screen readers

A logo is hidden from screen readers.
In a link, give the link a name.

```gjs live preview no-shadow
import { EmberLogo } from "nvp.ui/ember-logo";

<template>
  <a href="https://emberjs.com" style="font-size: 1.75rem">
    <EmberLogo />
    <span class="nvp__sr-only">Ember</span>
  </a>
</template>
```

To give the logo its own name, pass `role="img"`, an `aria-label`, and `aria-hidden="false"`:

```gjs live preview no-shadow
import { GitHubLogo } from "nvp.ui/github-logo";

<template><GitHubLogo role="img" aria-label="GitHub" aria-hidden="false" /></template>
```

## A link to GitHub

For a link to a repository, use [GitHubButton](/Docs/5-actions/github-button).

## Installation

```bash
pnpm add nvp.ui
```

## API Reference

### EmberLogo

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/ember-logo" @name="Signature" />
</template>
```

### GitHubLogo

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/github-logo"
    @name="Signature"
  />
</template>
```

### Styling

Public selectors:

|         key         | description                                      |
| :-----------------: | :----------------------------------------------- |
|    `.nvp__logo`     | Every logo. Sets the height and the alignment.   |
| `.nvp__ember-logo`  | The Ember logo. Sets the width from the height.  |
| `.nvp__github-logo` | The GitHub logo. Sets the width from the height. |

## Credit

The GitHub mark is from [Octicons](https://github.com/primer/octicons), under the MIT license.
The Ember logo belongs to the [Ember project](https://emberjs.com).
See [Third-party notices](https://github.com/NullVoxPopuli/nvp.ui/blob/main/THIRD-PARTY-NOTICES.md).
