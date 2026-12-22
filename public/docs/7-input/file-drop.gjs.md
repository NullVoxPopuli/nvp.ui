# FileDrop

A drop zone for files. A click opens the file picker. The component gives you the files, and does not upload them.

It is a styled [`FileDrop` from ember-primitives](https://ember-primitives.pages.dev/3-ui/file-drop).
To accept files dropped anywhere on the page, use `DocumentFileDrop` from the same package.

```gjs live preview no-shadow
import { FileDrop } from "nvp.ui/file-drop";
import { tracked } from "@glimmer/tracking";

const picked = tracked([]);
const take = (files) => (picked.value = files);

<template>
  <FileDrop @multiple={{true}} @onFiles={{take}} />

  <ul>
    {{#each picked.value as |file|}}
      <li>{{file.name}} ({{file.size}} bytes)</li>
    {{/each}}
  </ul>
</template>
```

## Accepted types and custom text

`@accept` has the syntax of the `accept` attribute of a file input. Dropped files of other types are ignored.

The default block replaces the text in the zone. `isDragging` is `true` while files are over it.

```gjs live preview no-shadow
import { FileDrop } from "nvp.ui/file-drop";
import { tracked } from "@glimmer/tracking";

const video = tracked(undefined);
const take = (files) => (video.value = files[0]);

<template>
  <FileDrop @accept="video/*" @onFiles={{take}} as |zone|>
    {{#if zone.isDragging}}
      Let go to load the video
    {{else}}
      Drop a video here, or click to choose one
    {{/if}}
  </FileDrop>

  {{#if video.value}}
    <p>Loaded {{video.value.name}}</p>
  {{/if}}
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- The zone is a `<label>` for a file `<input>`, so its text names the input.
- The input is visually hidden but focusable, and the zone shows its focus ring.
- `Enter` or `Space` opens the file picker.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/file-drop" @name="Signature" />
</template>
```

### State Attributes

|        key        | description                           |
| :---------------: | :------------------------------------ |
| `[data-dragging]` | present while files are over the zone |

### Styling

| CSS variable               | default               |
| :------------------------- | :-------------------- |
| `--file-drop-border-color` | `--color-text` at 35% |
| `--file-drop-active-color` | `--color-primary`     |
| `--file-drop-padding`      | `--padding-4`         |
