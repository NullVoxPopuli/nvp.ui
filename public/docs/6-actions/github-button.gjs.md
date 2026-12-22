# GitHubButton

A link to a GitHub repository that looks like a [Button](/Docs/6-actions/button). It opens in a new tab.

```gjs live preview no-shadow
import { GitHubButton } from "nvp.ui/github-button";

<template><GitHubButton @repo="NullVoxPopuli/nvp.ui" /></template>
```

## The repository

`@repo` is `"org/repo"`, or any full URL, such as an issues page or a GitHub Enterprise server.

```gjs live preview no-shadow
import { GitHubButton } from "nvp.ui/github-button";

<template>
  <GitHubButton @repo="NullVoxPopuli/nvp.ui" />
  <GitHubButton @repo="https://github.com/NullVoxPopuli/nvp.ui/issues">Issues</GitHubButton>
</template>
```

## Text

The default text is "GitHub". Pass a block to change it.
To hide the text on small screens, use `nvp__sr-only`, not `display: none`, so that the link keeps its accessible name.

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
    @module="declarations/components/github-button"
    @name="Signature"
  />
</template>
```

### State Attributes

none

### Styling

Public selectors:

|          key          | description                                        |
| :-------------------: | :------------------------------------------------- |
| `.nvp__github-button` | the `<a>`, which also has the `.nvp__button` class |
|  `.nvp__github-logo`  | the GitHub logo                                    |
