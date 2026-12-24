# Menu Button

A button with a menu of other actions, like the merge button on a GitHub pull request.

The main button runs the current action, and the caret button opens a menu. Picking an item from the menu makes it the current action, but doesn't run it.

You own the current action: pass it in as `@selected`, and get the new one from `@onSelect`. This way, the choice can live in the URL, in local storage, or in a tracked property.
`@onClick` receives the click event, and that's where you run the current action.

```gjs live preview no-shadow
import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { MenuButton } from "nvp.ui/menu-button";

const actions = [
  {
    id: "merge",
    title: "Create a merge commit",
    label: "Merge pull request",
    description:
      "All commits from this branch will be added to the base branch via a merge commit.",
  },
  {
    id: "squash",
    title: "Squash and merge",
    label: "Squash and merge",
    description:
      "The commits from this branch will be combined into one commit in the base branch.",
  },
  {
    id: "rebase",
    title: "Rebase and merge",
    label: "Rebase and merge",
    description: "The commits from this branch will be rebased and added to the base branch.",
  },
];

export default class Demo extends Component {
  @tracked method = "merge";
  @tracked log = "Nothing merged yet";

  select = (action) => (this.method = action.id);
  merge = () => (this.log = `Ran: ${actions.find((a) => a.id === this.method).title}`);

  <template>
    <MenuButton
      @actions={{actions}}
      @selected={{this.method}}
      @onSelect={{this.select}}
      @onClick={{this.merge}}
      @variant="primary"
      @label="Merge"
      @menuLabel="Choose merge method"
    />
    <p aria-live="polite">{{this.log}}</p>
  </template>
}
```

## Custom items

`@actions` is the short form. If you need more control, leave it out and use two blocks:

- `<:default>` is the content of the main button
- `<:menu as |Items|>` is the content of the menu. `Items` has the `Item`, `LinkItem`, and `Separator` from [Menu](/Docs/6-actions/menu), as well as `Choice`

`Choice` is the same item that `@actions` uses, with a check mark, a title, and a description. It takes `@checked`, `@description`, `@disabled`, and `@onSelect`.

```gjs live preview no-shadow
import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { MenuButton } from "nvp.ui/menu-button";

export default class Demo extends Component {
  @tracked format = "pdf";
  @tracked log = "Nothing exported yet";

  get name() {
    return this.format.toUpperCase();
  }

  is = (format) => this.format === format;
  choose = (format) => () => (this.format = format);
  exportFile = () => (this.log = `Exported as ${this.name}`);
  openSettings = () => (this.log = "Opened the export settings");

  <template>
    <MenuButton @onClick={{this.exportFile}} @label="Export" @menuLabel="Choose a format">
      <:default>Export as {{this.name}}</:default>
      <:menu as |Items|>
        <Items.Choice @checked={{this.is "pdf"}} @onSelect={{this.choose "pdf"}}>PDF</Items.Choice>
        <Items.Choice
          @checked={{this.is "csv"}}
          @description="Only the table, no charts."
          @onSelect={{this.choose "csv"}}
        >CSV</Items.Choice>
        <Items.Separator />
        <Items.Item @onSelect={{this.openSettings}}>Export settings…</Items.Item>
        <Items.LinkItem @href="/Docs/6-actions/menu">About menus</Items.LinkItem>
      </:menu>
    </MenuButton>
    <p aria-live="polite">{{this.log}}</p>
  </template>
}
```

## Variants

Every `<Button>` variant works, and applies to both buttons.

```gjs live preview no-shadow
import { MenuButton } from "nvp.ui/menu-button";

const actions = [
  { id: "delete", title: "Delete branch", description: "Delete this branch on the remote." },
  {
    id: "close",
    title: "Close and delete",
    description: "Close the pull request, then delete the branch.",
  },
];

const noop = () => {};

<template>
  <div style="display: flex; flex-wrap: wrap; gap: 1rem; align-items: start;">
    <MenuButton
      @actions={{actions}}
      @onClick={{noop}}
      @variant="danger"
      @label="Delete"
      @menuLabel="Choose how to delete"
    />
    <MenuButton
      @actions={{actions}}
      @onClick={{noop}}
      @variant="secondary"
      @label="Delete"
      @menuLabel="Choose how to delete"
    />
    <MenuButton
      @actions={{actions}}
      @onClick={{noop}}
      @label="Delete"
      @menuLabel="Choose how to delete"
    />
  </div>
</template>
```

## Disabled

`@disabled` is the reason that the whole control is disabled. The main button stays focusable and shows the reason, like any other disabled `<Button>`, and the caret button can't be focused or opened.

A single action can be disabled with `disabled: true`. It'll still be in the menu, but it can't become the current action.

```gjs live preview no-shadow
import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { MenuButton } from "nvp.ui/menu-button";

const actions = [
  { id: "merge", title: "Create a merge commit", label: "Merge pull request" },
  { id: "squash", title: "Squash and merge" },
  {
    id: "rebase",
    title: "Rebase and merge",
    description: "Rebase merging is turned off in the settings of this repository.",
    disabled: true,
  },
];

const noop = () => {};

export default class Demo extends Component {
  @tracked method = "merge";

  select = (action) => (this.method = action.id);

  <template>
    <div style="display: flex; flex-wrap: wrap; gap: 1rem; align-items: start;">
      <MenuButton
        @actions={{actions}}
        @onClick={{noop}}
        @variant="primary"
        @disabled="The required check 'test (ubuntu-latest)' failed, and 1 more approving review is required."
        @label="Merge"
        @menuLabel="Choose merge method"
      />
      <MenuButton
        @actions={{actions}}
        @selected={{this.method}}
        @onSelect={{this.select}}
        @onClick={{noop}}
        @variant="primary"
        @label="Merge"
        @menuLabel="Choose merge method"
      />
    </div>
  </template>
}
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- the two buttons are in a [ButtonGroup](/Docs/6-actions/button-group), which is a `role="group"` element named by `@label`
- the caret button is named by `@menuLabel`, and has `aria-haspopup` and `aria-expanded`
- the menu items are `menuitemradio` items, where `aria-checked` is `"true"` on the current action
- the title of an item is its accessible name, and the description is its accessible description
- arrow keys move through the items, Enter picks one, and Escape closes the menu, same as in [Menu](/Docs/6-actions/menu)
- disabled items stay focusable via `aria-disabled`, and clicking one keeps the menu open
- when the whole control is disabled, the main button is still focusable, so keyboard and screen-reader users can get to the reason

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/menu-button/component"
    @name="Signature"
  />
</template>
```

### MenuButtonItems

The items in the `<:menu>` block.

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs
    @package="."
    @module="declarations/components/menu-button/component"
    @name="MenuButtonItems"
  />
</template>
```

### Choice

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/menu-button/component"
    @name="ChoiceSignature"
  />
</template>
```

### MenuButtonAction

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs
    @package="."
    @module="declarations/components/menu-button/component"
    @name="MenuButtonAction"
  />
</template>
```

### State Attributes

|        key        | description                                            |
| :---------------: | :----------------------------------------------------- |
| `[data-variant]`  | on the group and on both buttons, mirroring `@variant` |
| `[aria-checked]`  | `"true"` on the menu item of the current action        |
| `[aria-disabled]` | on a disabled item, and on both buttons when disabled  |

### Styling

|             key             | description                          |
| :-------------------------: | :----------------------------------- |
|     `.nvp__menu-button`     | the ButtonGroup                      |
| `.nvp__menu-button__action` | the main button                      |
| `.nvp__menu-button__toggle` | the caret button that opens the menu |
|  `.nvp__menu-button__menu`  | the menu content                     |
|  `.nvp__menu-button__item`  | one menu item                        |

|           variable            | description                      |
| :---------------------------: | :------------------------------- |
| `--menu-button-divider-color` | the line between the two buttons |
|  `--menu-button-menu-width`   | the widest the menu gets         |
