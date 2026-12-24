# GitHubButton

A link to a GitHub repository that looks like a [Button](/Docs/6-actions/button), and opens in a new tab.

```gjs live preview no-shadow
import { GitHubButton } from "nvp.ui/github-button";

<template><GitHubButton @repo="NullVoxPopuli/nvp.ui" /></template>
```

## The repository

`@repo` can be `"org/repo"`, or a full URL. With a full URL, you can link to any page, such as the repository's issues, or to a GitHub Enterprise server.

```gjs live preview no-shadow
import { GitHubButton } from "nvp.ui/github-button";

<template>
  <GitHubButton @repo="NullVoxPopuli/nvp.ui" />
  <GitHubButton @repo="https://github.com/NullVoxPopuli/nvp.ui/issues">Issues</GitHubButton>
</template>
```

## Text

The text is "GitHub" by default, and you can pass a block to change it.
If you want to hide the text on small screens, use `nvp__sr-only` instead of `display: none`, so that the link keeps its name for screen readers.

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
