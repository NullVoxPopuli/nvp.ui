# ToggleButton

A [Button](/Docs/6-actions/button) with an on/off state, for example for mute or loop.

```gjs live preview no-shadow
import { ToggleButton } from "nvp.ui/toggle-button";
import { tracked } from "@glimmer/tracking";
import VolumeOff from "@material-symbols/svg-600/outlined/volume_off-fill.svg";
import VolumeUp from "@material-symbols/svg-600/outlined/volume_up-fill.svg";

const muted = tracked(false);
const toggleMuted = () => (muted.value = !muted.value);
const mirrored = tracked(false);
const toggleMirrored = () => (mirrored.value = !mirrored.value);

<template>
  <ToggleButton @pressed={{muted.value}} @onClick={{toggleMuted}}>
    {{#if muted.value}}
      <VolumeOff width="1em" height="1em" fill="currentColor" aria-hidden="true" />
      Muted
    {{else}}
      <VolumeUp width="1em" height="1em" fill="currentColor" aria-hidden="true" />
      Mute
    {{/if}}
  </ToggleButton>

  <br /><br />
  <ToggleButton @pressed={{true}} @variant="primary">Primary</ToggleButton>
  <ToggleButton @pressed={{true}} @variant="secondary">Secondary</ToggleButton>
  <ToggleButton @pressed={{true}} @variant="danger">Danger</ToggleButton>

  <br /><br />
  <ToggleButton @pressed={{true}} @disabled="The audio engine has not started yet">
    Record
  </ToggleButton>

  <br /><br />
  <ToggleButton
    aria-label="Mirror"
    @pressed={{mirrored.value}}
    @onClick={{toggleMirrored}}
    @tooltip="Mirror the video (H)"
  >🪞</ToggleButton>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- Screen readers announce the state, for example "Mute, toggle button, pressed", per the [WAI-ARIA button pattern](https://www.w3.org/WAI/ARIA/apg/patterns/button/).
- `@disabled` and `@tooltip` work as on [Button](/Docs/6-actions/button#accessibility).

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/toggle-button"
    @name="Signature"
  />
</template>
```

### State Attributes

|       key        | description                                    |
| :--------------: | :--------------------------------------------- |
| `[aria-pressed]` | `"true"` or `"false"`: the value of `@pressed` |

### Styling

A pressed toggle looks the same as a `Button` that is held down (`:active`).
