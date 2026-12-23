# GitHubButton

A link to a GitHub repository, with the look of a [Button](/Docs/6-actions/button).
It opens the repository in a new tab.

```gjs live preview no-shadow
import { GitHubButton } from "nvp.ui/github-button";

<template><GitHubButton @repo="NullVoxPopuli/nvp.ui" /></template>
```

## The repository

`@repo` takes the repository as `"org/repo"`, or as a full URL.
A full URL can go to any page, such as the issues of the repository or a GitHub Enterprise server.

```gjs live preview no-shadow
import { GitHubButton } from "nvp.ui/github-button";

<template>
  <GitHubButton @repo="NullVoxPopuli/nvp.ui" />
  <GitHubButton @repo="https://github.com/NullVoxPopuli/nvp.ui/issues">Issues</GitHubButton>
</template>
```

## Text

The default text is "GitHub". Give a block to change it.
If the text is hidden on small screens, hide it with `nvp__sr-only`, not with `display: none`, so the link keeps its name for screen readers.

```gjs live preview no-shadow
import { GitHubButton } from "nvp.ui/github-button";

<template>
  <GitHubButton @repo="NullVoxPopuli/nvp.ui">Source code</GitHubButton>
  <GitHubButton @repo="NullVoxPopuli/nvp.ui"><span class="nvp__sr-only">GitHub</span></GitHubButton>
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
    @module="declarations/components/github-button/component"
    @name="Signature"
  />
</template>
```

### State Attributes

none

### Styling

Public selectors:

|          key          | description                                       |
| :-------------------: | :------------------------------------------------ |
| `.nvp__github-button` | The anchor. It also has the `.nvp__button` class. |
|  `.nvp__github-logo`  | The GitHub logo in the link                       |
