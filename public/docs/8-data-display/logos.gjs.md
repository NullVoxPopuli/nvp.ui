# Logos

The GitHub and Ember logos, which Material Symbols does not have. Each logo is as tall as the text around it.
The GitHub logo takes the text color. The Ember logo has its brand colors.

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

## Ember logo colors

`@color` is `"red"` (the default), `"black"`, or `"white"`, the colors that the [Ember brand guidelines](https://emberjs.com/logos/) allow.

- On black or white, use red.
- On other colors, use black or white, whichever has more contrast.
- On Ember red, use white.

Do not change the logo in other ways, remove the ® mark, or suggest that the Ember project endorses yours.

```gjs live preview no-shadow
import { EmberLogo } from "nvp.ui/ember-logo";

<template>
  <div style="display: flex; gap: 1rem; font-size: 2rem">
    <span style="background: #FDFDFD; padding: 0.5rem 1rem"><EmberLogo /></span>
    <span style="background: #212121; padding: 0.5rem 1rem"><EmberLogo /></span>
    <span style="background: #74B0CE; padding: 0.5rem 1rem"><EmberLogo @color="black" /></span>
    <span style="background: #DB3122; padding: 0.5rem 1rem"><EmberLogo @color="white" /></span>
  </div>
</template>
```

## Accessible names

Logos are hidden from screen readers by default. If a link has only a logo, name the link.

```gjs live preview no-shadow
import { EmberLogo } from "nvp.ui/ember-logo";

<template>
  <a href="https://emberjs.com" style="font-size: 1.75rem">
    <EmberLogo />
    <span class="nvp__sr-only">Ember</span>
  </a>
</template>
```

To name the logo itself, pass `role="img"`, an `aria-label`, and `aria-hidden="false"`:

```gjs live preview no-shadow
import { GitHubLogo } from "nvp.ui/github-logo";

<template><GitHubLogo role="img" aria-label="GitHub" aria-hidden="false" /></template>
```

For a link to a repository, use [GitHubButton](/Docs/6-actions/github-button).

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

|         key         | description     |
| :-----------------: | :-------------- |
|    `.nvp__logo`     | every logo      |
| `.nvp__ember-logo`  | the Ember logo  |
| `.nvp__github-logo` | the GitHub logo |

## Credit

The GitHub mark is from [Octicons](https://github.com/primer/octicons), under the MIT license.
The Ember logo is a trademark of Tilde Inc.
See [Third-party notices](https://github.com/NullVoxPopuli/nvp.ui/blob/main/THIRD-PARTY-NOTICES.md).
