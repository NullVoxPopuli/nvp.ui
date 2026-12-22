# Tabs

Shows one panel at a time, with a row of tabs to select it. The first tab is selected by default.

```gjs live preview no-shadow
import { Tabs } from "nvp.ui/tabs";

<template>
  <Tabs as |Tab|>
    <Tab @label="Red" @content="Apple" />
    <Tab @label="Purple" @content="Blueberries" />
    <Tab @label="Yellow" @content="Banana" />
  </Tabs>
</template>
```

## Writing a tab

`<Tabs>` yields a `Tab` component, which takes one of:

- `@label` and `@content`, each a string or a component
- `@label` and a default block for the panel
- `<:button>` and `<:content>` blocks, for markup in the tab

```gjs live preview no-shadow
import { Tabs } from "nvp.ui/tabs";

<template>
  <Tabs as |Tab|>
    <Tab @label="Arguments" @content="The panel text comes from @content." />

    <Tab @label="Default block">
      <p>The panel comes from the <strong>default block</strong>.</p>
    </Tab>

    <Tab>
      <:button><em>Named</em> blocks</:button>
      <:content>
        <p>The tab and the panel come from the named blocks.</p>
      </:content>
    </Tab>
  </Tabs>
</template>
```

## Orientation

`@orientation` is the side of the panel that the tabs are on: `top` (the default), `bottom`, `left`, or `right`.

```gjs live preview no-shadow
import { Tabs } from "nvp.ui/tabs";

<template>
  <div class="orientations">
    {{#each (array "top" "bottom" "left" "right") as |orientation|}}
      <Tabs @orientation={{orientation}} as |Tab|>
        <Tab @label="Red" @content={{orientation}} />
        <Tab @label="Purple" @content="Blueberries" />
      </Tabs>
    {{/each}}
  </div>

  <style>
    @scope {
      .orientations {
        display: grid;
        gap: 1rem;
      }
    }
  </style>
</template>
```

## Variants

`@variant` sets the color of the selected tab: `primary` (the default), `secondary`, or `danger`.

```gjs live preview no-shadow
import { Tabs } from "nvp.ui/tabs";

<template>
  <div class="variants">
    {{#each (array "primary" "secondary" "danger") as |variant|}}
      <Tabs @variant={{variant}} as |Tab|>
        <Tab @label="Red" @content={{variant}} />
        <Tab @label="Purple" @content="Blueberries" />
      </Tabs>
    {{/each}}
  </div>

  <style>
    @scope {
      .variants {
        display: grid;
        gap: 1rem;
      }
    }
  </style>
</template>
```

## Accessibility

`<Tabs>` follows the [WAI-ARIA tabs pattern](https://www.w3.org/WAI/ARIA/apg/patterns/tabs/), through the [ember-primitives Tabs](https://ember-primitives.pages.dev/3-ui/tabs).

- The tabs are one tab stop. The arrow keys move between them, and wrap.
- Focusing a tab selects it.
- Tab moves focus into the panel.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/tabs" @name="Signature" />
</template>
```

### Tab

| Argument   | Type                      |                                                                                |
| ---------- | ------------------------- | ------------------------------------------------------------------------------ |
| `@label`   | `string \| ComponentLike` | the text or component in the tab                                               |
| `@content` | `string \| ComponentLike` | the text or component in the panel. Without it, the default block is the panel |

Without `@label`, the `<:button>` block is the tab and the `<:content>` block is the panel.

### Classes & Attributes

| Selector               |                                                                       |
| ---------------------- | --------------------------------------------------------------------- |
| `.nvp__tabs`           | the root element                                                      |
| `[data-orientation]`   | on the root: `top`, `bottom`, `left`, or `right`, from `@orientation` |
| `[data-variant]`       | on the root: `primary`, `secondary`, or `danger`, from `@variant`     |
| `.nvp__tabs__tab`      | each tab                                                              |
| `.nvp__tabs__tabpanel` | the panel                                                             |

### CSS Variables

| Name                       | Description                                                   |
| -------------------------- | ------------------------------------------------------------- |
| `--highlight-color`        | the color of the selected tab. Set by `@variant`              |
| `--tab-selected-height`    | the thickness of the selected tab's edge. Default: `10px`     |
| `--tabpanel-border-radius` | the corner radius of the panel. Default: `var(--radius)`      |
| `--tabpanel-border-style`  | the border style of the panel. Default: `var(--border-style)` |
| `--tabpanel-border-width`  | the border width of the panel. Default: `var(--border-width)` |
