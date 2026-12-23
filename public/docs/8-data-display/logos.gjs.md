# Logos

Material Symbols has no brand logos, so nvp.ui has the logos that its users need most.
Each logo is as tall as the text.
The GitHub logo has the text color. The Ember logo has the colors of the Ember brand.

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

The [Ember brand guidelines](https://emberjs.com/logos/) allow three colors for the logo.
`@color` takes `"red"` (the default), `"black"`, or `"white"`.

- Use red on a black or white background.
- On other backgrounds, use black or white, whichever has more contrast.
- On an Ember red background, use only white.

Do not change the logo in other ways: no other colors, no effects, no stretch, and keep the ® mark.
The logo shows that a project uses Ember. It must not look like an endorsement by the Ember project.
Read the [brand guidelines](https://emberjs.com/logos/) before you use the logo.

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
The Ember logo is a trademark of Tilde Inc. Use it as the [Ember brand guidelines](https://emberjs.com/logos/) say.
See [Third-party notices](https://github.com/NullVoxPopuli/nvp.ui/blob/main/THIRD-PARTY-NOTICES.md).
