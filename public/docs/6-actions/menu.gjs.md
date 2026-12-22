# Menu

A button that opens a dropdown menu.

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

Put the icon before the label. No extra CSS is needed.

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

## Floating action button

`menu.trigger` makes any `<Button>` the trigger. Here, CSS places the items on an arc.
The arrow keys follow DOM order, so order the items as they appear.

```gjs live preview no-shadow
import Add from "@material-symbols/svg-600/outlined/add.svg";
import Calendar from "@material-symbols/svg-600/outlined/event.svg";
import Link from "@material-symbols/svg-600/outlined/link.svg";
import Note from "@material-symbols/svg-600/outlined/note_add.svg";
import Photo from "@material-symbols/svg-600/outlined/photo_camera.svg";
import { Button } from "nvp.ui/button";
import { Menu } from "nvp.ui/menu";

const noop = () => {};

<template>
  <div class="fab-radial-demo">
    <Menu @placement="top-end" as |menu|>
      <Button @variant="primary" class="fab-radial-trigger" aria-label="Create" {{menu.trigger}}>
        <Add width="1.5em" height="1.5em" fill="currentColor" aria-hidden="true" />
      </Button>

      <menu.Content class="fab-radial-menu" aria-label="Create" as |Items|>
        <Items.Item @onSelect={{noop}} class="fab-radial-item" style="--i: 0" aria-label="Note">
          <Note width="1.25em" height="1.25em" fill="currentColor" aria-hidden="true" />
        </Items.Item>
        <Items.Item @onSelect={{noop}} class="fab-radial-item" style="--i: 1" aria-label="Photo">
          <Photo width="1.25em" height="1.25em" fill="currentColor" aria-hidden="true" />
        </Items.Item>
        <Items.Item @onSelect={{noop}} class="fab-radial-item" style="--i: 2" aria-label="Link">
          <Link width="1.25em" height="1.25em" fill="currentColor" aria-hidden="true" />
        </Items.Item>
        <Items.Item @onSelect={{noop}} class="fab-radial-item" style="--i: 3" aria-label="Event">
          <Calendar width="1.25em" height="1.25em" fill="currentColor" aria-hidden="true" />
        </Items.Item>
      </menu.Content>
    </Menu>
  </div>

  <style>
    .fab-radial-demo {
      position: relative;
      height: 14rem;
      border: 1px dashed color-mix(in oklab, currentColor 30%, transparent);
      border-radius: 0.5rem;
    }

    .fab-radial-trigger {
      position: absolute;
      right: 1rem;
      bottom: 1rem;
      width: 3.5rem;
      height: 3.5rem;
      place-items: center;
      place-content: center;
      --radius: 50%;
      --button-padding-x: 0;
      --button-padding-y: 0;

      /* A block svg, so the line box does not push the icon up */
      svg {
        display: block;
        transition: rotate var(--fade-duration);
      }

      &[aria-expanded="true"] svg {
        rotate: 45deg;
      }
    }

    /**
     * The menu places the content above the trigger, with the right edges lined up
     * and a 6px gap. The items are on an arc around the center of the trigger:
     * --i 0 is straight up, and the last item is straight left.
     */
    .fab-radial-menu.nvp__menu__content.surface {
      --fab: 3.5rem;
      --item: 2.75rem;
      --arc: 6.75rem;
      --fab-offset: 6px;
      --count: 4;

      min-width: 0;
      width: calc(var(--fab) / 2 + var(--arc) + var(--item) / 2);
      height: calc(var(--arc) + var(--item) / 2 - var(--fab) / 2 - var(--fab-offset));
      padding: 0;
      border: none;
      background: transparent;
      box-shadow: none;
      overflow: visible;
      transform-origin: bottom right;
    }

    .fab-radial-menu .fab-radial-item.nvp__menu__item {
      --angle: calc(var(--i) * 90deg / (var(--count) - 1));
      --dx: calc(var(--arc) * sin(var(--angle)));
      --dy: calc(var(--arc) * cos(var(--angle)));

      position: absolute;
      right: calc(var(--fab) / 2 + var(--dx) - var(--item) / 2);
      bottom: calc(var(--dy) - var(--fab-offset) - var(--fab) / 2 - var(--item) / 2);
      width: var(--item);
      height: var(--item);
      justify-content: center;
      padding: 0;
      --radius: 50%;
      background: color-mix(
        in oklab,
        var(--color-page-background),
        var(--surface-nesting-color-mix) var(--surface-nesting)
      );
      transition:
        background 0.1s,
        translate var(--fade-duration) calc(var(--i) * 30ms);

      &:hover,
      &:focus,
      &:focus-visible {
        background: color-mix(in oklab, var(--color-primary) 30%, var(--color-page-background));
      }

      /* The focus ring is a box-shadow too */
      &:not(:focus-visible) {
        box-shadow: 0 2px 6px color-mix(in oklab, black 30%, transparent);
      }

      /* Each item starts at the center of the trigger */
      @starting-style {
        translate: var(--dx) var(--dy);
      }
    }

    /**
     * The hint goes above the arc, because below it covers the trigger.
     * With no menu panel to hang from, it gets all four borders.
     */
    .fab-radial-menu ~ .nvp__menu__kbd-hints {
      top: auto;
      bottom: anchor(top);
      translate: -100% -0.75rem;
      border-top: var(--border-width) var(--border-style)
        color-mix(in oklab, var(--surface-background-color) 100%, black 30%);
      border-radius: var(--radius);
    }
  </style>
</template>
```

## Account switcher

`@variant="bare"` removes the button styles from the trigger. Mark the current account's `LinkItem` with `aria-current`.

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

- The arrow keys move between items, Enter selects one, and Escape closes the menu.
- The open menu shows keyboard hints at the bottom, except on touch devices.
- The trigger has `aria-expanded`. The caret is hidden from screen readers.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature @package="." @module="declarations/components/menu" @name="Signature" />
</template>
```

### State Attributes

|   attribute    | values                                              | description                             |
| :------------: | :-------------------------------------------------- | :-------------------------------------- |
| `data-variant` | `primary`, `secondary`, `danger`, `default`, `bare` | on the trigger: the value of `@variant` |

### Styling

Public selectors:

|           key           | description                                  |
| :---------------------: | :------------------------------------------- |
|  `.nvp__menu__trigger`  | the trigger                                  |
|   `.nvp__menu__caret`   | the caret in the trigger                     |
|  `.nvp__menu__content`  | the menu                                     |
|   `.nvp__menu__item`    | an `Item`                                    |
| `.nvp__menu__link-item` | a `LinkItem`                                 |
| `.nvp__menu__separator` | a `Separator`                                |
| `.nvp__menu__kbd-hints` | the keyboard hints at the bottom of the menu |
