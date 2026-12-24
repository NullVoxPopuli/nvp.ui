# Logos

Material Symbols doesn't have brand logos, so nvp.ui has the ones that its users need most.
Each logo is as tall as the text around it. The GitHub logo is the same color as the text, and the Ember logo uses Ember's brand colors.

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

The [Ember brand guidelines](https://emberjs.com/logos/) allow three colors for the logo, so `@color` can be `"red"` (the default), `"black"`, or `"white"`.

- Use red on a black or white background
- On other backgrounds, use black or white, whichever has more contrast
- On an Ember-red background, only use white

Don't change the logo in any other way: no other colors, no effects, no stretching, and keep the ®.
The logo is for showing that a project uses Ember, and must not look like an endorsement by the Ember project. Read the [brand guidelines](https://emberjs.com/logos/) before using it.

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

## Names for screen readers

Logos are hidden from screen readers by default, so if a link only has a logo in it, the link needs a name.

```gjs live preview no-shadow
import { EmberLogo } from "nvp.ui/ember-logo";

<template>
  <a href="https://emberjs.com" style="font-size: 1.75rem">
    <EmberLogo />
    <span class="nvp__sr-only">Ember</span>
  </a>
</template>
```

If you want the logo to have its own name, pass `role="img"`, an `aria-label`, and `aria-hidden="false"`:

```gjs live preview no-shadow
import { GitHubLogo } from "nvp.ui/github-logo";

<template><GitHubLogo role="img" aria-label="GitHub" aria-hidden="false" /></template>
```

## A link to GitHub

For linking to a repository, there's [GitHubButton](/Docs/6-actions/github-button).

## Installation

```bash
pnpm add nvp.ui
```

## API Reference

### EmberLogo

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/ember-logo/component"
    @name="Signature"
  />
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
The Ember logo is a trademark of Tilde Inc, so follow the [Ember brand guidelines](https://emberjs.com/logos/) when using it.
See also the [third-party notices](https://github.com/NullVoxPopuli/nvp.ui/blob/main/THIRD-PARTY-NOTICES.md).
