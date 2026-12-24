# ToggleButton

A toggle button is a button with persistent on / off state (mute, loop, record-arm, etc).
It composes the [Button](/Docs/6-actions/button) component, so disabled toggles
still explain _why_ they are disabled, and adds the `aria-pressed` attribute --
which is what tells assistive technology that the button is a toggle, and whether
that toggle is currently on.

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

- screen-reader users hear the toggle state, e.g. "Mute, toggle button, pressed", per the [WAI-ARIA button pattern](https://www.w3.org/WAI/ARIA/apg/patterns/button/)
- everything from [Button](/Docs/6-actions/button) applies: the toggle is always focusable, and the disabled reason is a focusable tooltip
- `@tooltip` shows a hint on hover and on keyboard focus, for toggles that only have an icon. If `@disabled` is set, the disabled reason is shown instead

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

|       key        | description                                 |
| :--------------: | :------------------------------------------ |
| `[aria-pressed]` | `"true"` or `"false"`, mirroring `@pressed` |

### Styling

Pressed toggles (`[aria-pressed="true"]`) render with the same held-down look as
an `:active` button.
