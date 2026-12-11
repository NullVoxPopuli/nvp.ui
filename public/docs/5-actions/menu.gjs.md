# Menu

A dropdown menu with full keyboard navigation, variant theming, and keyboard shortcut hints. Built on `ember-primitives` Menu.

The trigger ends with a caret (`arrow_drop_down`), which points up while the menu is open.

```gjs live preview no-shadow
import { Menu } from "nvp.ui/menu";

const noop = () => {};

<template>
  <div style="display: flex; gap: 1rem; align-items: start;">
    <Menu as |menu|>
      <menu.Trigger>Actions</menu.Trigger>
      <menu.Content as |Items|>
        <Items.Item @onSelect={{noop}}>New File</Items.Item>
        <Items.Item @onSelect={{noop}}>Open...</Items.Item>
        <Items.Item @onSelect={{noop}}>Save</Items.Item>
        <Items.Separator />
        <Items.Item @onSelect={{noop}}>Close</Items.Item>
      </menu.Content>
    </Menu>

    <Menu @variant="primary" as |menu|>
      <menu.Trigger>Primary</menu.Trigger>
      <menu.Content as |Items|>
        <Items.Item @onSelect={{noop}}>Deploy</Items.Item>
        <Items.Item @onSelect={{noop}}>Rollback</Items.Item>
      </menu.Content>
    </Menu>

    <Menu @variant="secondary" as |menu|>
      <menu.Trigger>Secondary</menu.Trigger>
      <menu.Content as |Items|>
        <Items.Item @onSelect={{noop}}>Edit</Items.Item>
        <Items.Item @onSelect={{noop}}>Duplicate</Items.Item>
      </menu.Content>
    </Menu>

    <Menu @variant="danger" as |menu|>
      <menu.Trigger>Danger</menu.Trigger>
      <menu.Content as |Items|>
        <Items.Item @onSelect={{noop}}>Delete</Items.Item>
        <Items.Item @onSelect={{noop}}>Reset</Items.Item>
      </menu.Content>
    </Menu>
  </div>
</template>
```

## Items with icons

Each item is a row, so an icon and its label line up with no extra CSS.

```gjs live preview no-shadow
import ContentCopy from "@material-symbols/svg-600/outlined/content_copy.svg";
import Delete from "@material-symbols/svg-600/outlined/delete.svg";
import Share from "@material-symbols/svg-600/outlined/share.svg";
import { Menu } from "nvp.ui/menu";

const noop = () => {};

<template>
  <Menu as |menu|>
    <menu.Trigger>File</menu.Trigger>
    <menu.Content as |Items|>
      <Items.Item @onSelect={{noop}}>
        <ContentCopy width="1em" height="1em" fill="currentColor" aria-hidden="true" />
        Copy link
      </Items.Item>
      <Items.Item @onSelect={{noop}}>
        <Share width="1em" height="1em" fill="currentColor" aria-hidden="true" />
        Share
      </Items.Item>
      <Items.Separator />
      <Items.Item @onSelect={{noop}}>
        <Delete width="1em" height="1em" fill="currentColor" aria-hidden="true" />
        Delete
      </Items.Item>
    </menu.Content>
  </Menu>
</template>
```

## Account switcher

A real-world composition: a sidebar's account switcher. The `bare`
variant removes the trigger's button chrome so it aligns flush with
the navigation around it, and `LinkItem` keeps switching as plain
navigation — the current account is marked with `aria-current`.

```gjs live preview no-shadow
import { Menu } from "nvp.ui/menu";
import { Navigation } from "nvp.ui/navigation";
import { NavigationList } from "nvp.ui/navigation-list";

const accounts = [
  { slug: "nullvoxp", name: "NullVoxPopuli", current: true },
  { slug: "glimdown", name: "glimdown", current: false },
];

<template>
  <div style="max-width: 14rem;">
    <Navigation aria-label="Example sidebar">
      <Menu @variant="bare" as |menu|>
        <menu.Trigger style="width: 100%" aria-label="NullVoxPopuli, switch account">
          NullVoxPopuli
        </menu.Trigger>

        <menu.Content as |Items|>
          {{#each accounts as |account|}}
            <Items.LinkItem @href="#{{account.slug}}" aria-current={{if account.current "true"}}>
              {{account.name}}
            </Items.LinkItem>
          {{/each}}
        </menu.Content>
      </Menu>

      <NavigationList @label="Manage">
        <li><a href="#links">Links</a></li>
        <li><a href="#users">Users</a></li>
      </NavigationList>
    </Navigation>
  </div>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- Full keyboard navigation with arrow keys, Enter to select, Escape to close
- Keyboard shortcut hints displayed at the bottom of the open menu
- Hints are hidden on touch devices via `@media (pointer: coarse)`
- Menu trigger and items are focusable and keyboard-accessible
- The caret is hidden from screen readers. The trigger's `aria-expanded` tells them if the menu is open.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/menu" @name="Signature" />
</template>
```

### State Attributes

|   attribute    | values                                              | description                                                     |
| :------------: | :-------------------------------------------------- | :-------------------------------------------------------------- |
| `data-variant` | `primary`, `secondary`, `danger`, `default`, `bare` | Trigger button color variant (`bare` removes the button chrome) |

### Styling

Public selectors:

|           key           | description                         |
| :---------------------: | :---------------------------------- |
|  `.nvp__menu__trigger`  | Trigger button                      |
|   `.nvp__menu__caret`   | Caret at the end of the trigger     |
|  `.nvp__menu__content`  | Dropdown content container          |
|   `.nvp__menu__item`    | Menu item button                    |
| `.nvp__menu__link-item` | Menu link item                      |
| `.nvp__menu__separator` | Visual separator line               |
| `.nvp__menu__kbd-hints` | Keyboard hint bar at bottom of menu |
