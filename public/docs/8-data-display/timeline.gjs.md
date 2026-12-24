# Timeline

A timeline built on CSS grid + subgrid. It can be a vertical activity feed or a horizontal stepper, with a status for each item, and room for longer content.

## Vertical

`@indicator` is the short way to add an icon, and the default block is the content.

```gjs live preview no-shadow
import { Timeline } from "nvp.ui/timeline";

<template>
  <Timeline as |Item|>
    <Item @status="complete" @indicator="&#x2714;">
      <strong>alice</strong>
      approved these changes
      <div class="meta">Today</div>
    </Item>

    <Item @status="complete" @indicator="&#x1F3F7;">
      <strong>bob</strong>
      added tag
      <code>feature</code>
      <div class="meta">2 days ago</div>
    </Item>

    <Item @status="current" @indicator="&#x25B6;">
      <strong>ci</strong>
      running deploy pipeline
      <div class="meta">Just now</div>
    </Item>

    <Item @indicator="&#x1F680;">
      Release to production
      <div class="meta">Pending</div>
    </Item>
  </Timeline>

  <style>
    @scope {
      .meta {
        font-size: 0.8rem;
        opacity: 0.6;
        margin-top: 0.25rem;
      }
      code {
        background: light-dark(#f0f0f0, #333);
        padding: 0.1em 0.4em;
        border-radius: 0.25rem;
        font-size: 0.85em;
      }
    }
  </style>
</template>
```

## Named blocks

If you need more control, there are the `<:indicator>` and `<:summary>` named blocks.

```gjs live preview no-shadow
import { Timeline } from "nvp.ui/timeline";

<template>
  <Timeline as |Item|>
    <Item @status="complete">
      <:indicator>&#x2714;</:indicator>
      <:summary>
        <strong>alice</strong>
        approved these changes
      </:summary>
    </Item>
    <Item @status="current">
      <:indicator>&#x25B6;</:indicator>
      <:summary>
        <strong>ci</strong>
        running deploy pipeline
      </:summary>
    </Item>
  </Timeline>
</template>
```

## Plain dots

Without `@indicator` or the `<:indicator>` block, each item gets a plain dot.

```gjs live preview no-shadow
import { Timeline } from "nvp.ui/timeline";

<template>
  <Timeline as |Item|>
    <Item @status="complete">Project kickoff</Item>
    <Item @status="complete">Design review</Item>
    <Item @status="current">Implementation</Item>
    <Item>Launch</Item>
  </Timeline>
</template>
```

## Expanded content

The `<:content>` block is for longer content, like comments or cards. It lines up with the summary via CSS subgrid.

```gjs live preview no-shadow
import { Timeline } from "nvp.ui/timeline";

<template>
  <Timeline as |Item|>
    <Item @status="complete">
      <:indicator>&#x1F441;</:indicator>
      <:summary>
        <strong>curtisss</strong>
        requested a review from
        <strong>james_rob</strong>
        <div class="meta">4 days ago</div>
      </:summary>
    </Item>

    <Item @status="complete">
      <:indicator>&#x1F4AC;</:indicator>
      <:summary>
        <strong>james_rob</strong>
        commented
        <div class="meta">4 days ago</div>
      </:summary>
      <:content>
        <div class="comment-card">
          Contrast slider goes a bit wild on the edges. Might want to clamp the range.
        </div>
      </:content>
    </Item>

    <Item @status="complete">
      <:indicator>&#x2714;</:indicator>
      <:summary>
        <strong>james_rob</strong>
        approved these changes
        <div class="meta">Today</div>
      </:summary>
    </Item>
  </Timeline>

  <style>
    @scope {
      .meta {
        font-size: 0.8rem;
        opacity: 0.6;
        margin-top: 0.25rem;
      }
      .comment-card {
        background: light-dark(#f8f8f8, #1a1a1a);
        border: 1px solid light-dark(#e4e4e7, #3f3f46);
        border-radius: 0.5rem;
        padding: 0.75rem 1rem;
        font-size: 0.9rem;
        margin-top: 0.25rem;
      }
    }
  </style>
</template>
```

## Horizontal

`@horizontal={{true}}` is for steppers and progress trackers.

```gjs live preview no-shadow
import { Timeline } from "nvp.ui/timeline";

<template>
  <Timeline @horizontal={{true}} as |Item|>
    <Item @status="complete" @indicator="&#x1F4B3;">Confirmed</Item>
    <Item @status="current" @indicator="&#x1F69A;">On its way</Item>
    <Item @indicator="&#x1F3E0;">Delivered</Item>
  </Timeline>
</template>
```

## Installation

```bash
pnpm add nvp.ui
```

## Anatomy

```js
import { Timeline } from "nvp.ui/timeline";
```

```gjs
import { Timeline } from "nvp.ui/timeline";

<template>
  <Timeline as |Item|>
    <Item @status="complete" @indicator="✓">
      Description goes here
    </Item>
  </Timeline>
</template>
```

## Status vs indicator

These control two different things:

- `@status` is the _color_ of the dot: green for `complete`, primary for `current`, and neutral for `incomplete`
- `@indicator` (or `<:indicator>`) is the _content_ of the dot, such as an icon, emoji, or text

You can use any status with any icon, or leave off the indicator for a plain dot.

## API Reference

### Timeline

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/timeline"
    @name="TimelineSignature"
  />
</template>
```

### Item (yielded)

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/timeline"
    @name="ItemSignature"
  />
</template>
```

### CSS Custom Properties

|          Property           |             Default             | Description                       |
| :-------------------------: | :-----------------------------: | :-------------------------------- |
|   `--timeline-line-color`   | `light-dark(#d4d4d8, #3f3f46)`  | Color of the connecting line      |
|   `--timeline-line-width`   |              `2px`              | Width of the connecting line      |
|    `--timeline-dot-size`    |            `2.25rem`            | Diameter of the indicator dot     |
|     `--timeline-dot-bg`     | `light-dark(#f4f4f5, #27272a)`  | Background of the default dot     |
|   `--timeline-dot-border`   | `light-dark(#e4e4e7, #3f3f46)`  | Border color of the default dot   |
|  `--timeline-content-gap`   |             `1rem`              | Gap between indicator and content |
|    `--timeline-item-gap`    |            `0.5rem`             | Vertical spacing between items    |
| `--timeline-complete-color` |            `#22c55e`            | Color for complete status         |
| `--timeline-current-color`  | `var(--color-primary, #3b82f6)` | Color for current status          |

### CSS Classes

|            Class            | Description                                      |
| :-------------------------: | :----------------------------------------------- |
|      `.nvp__timeline`       | The grid container                               |
|   `.nvp__timeline__item`    | A single timeline entry (subgrid row)            |
| `.nvp__timeline__indicator` | The indicator column (draws connecting line)     |
|    `.nvp__timeline__dot`    | The circular dot/icon                            |
|  `.nvp__timeline__summary`  | The summary/headline area                        |
|  `.nvp__timeline__content`  | Expanded inline content detail (subgrid-aligned) |
