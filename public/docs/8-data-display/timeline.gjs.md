# Timeline

A list of events or steps, vertical or horizontal.

## Vertical

`@indicator` sets the content of the dot, and the default block sets the summary.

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

For markup in the dot, use the `<:indicator>` and `<:summary>` blocks.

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

Without an indicator, the dot is plain.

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

## Details

The `<:content>` block adds details under the summary, such as a comment or a card.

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

Use `@horizontal={{true}}` for a stepper.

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

`@status` sets the color of the dot: green for `complete`, primary for `current`, and neutral for `incomplete`.
`@indicator` or `<:indicator>` sets its content. You can use either one without the other.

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

|          Property           |             Default             | Description                         |
| :-------------------------: | :-----------------------------: | :---------------------------------- |
|   `--timeline-line-color`   | `light-dark(#d4d4d8, #3f3f46)`  | color of the line                   |
|   `--timeline-line-width`   |              `2px`              | width of the line                   |
|    `--timeline-dot-size`    |            `2.25rem`            | diameter of the dot                 |
|     `--timeline-dot-bg`     | `light-dark(#f4f4f5, #27272a)`  | background of the dot               |
|   `--timeline-dot-border`   | `light-dark(#e4e4e7, #3f3f46)`  | border color of the dot             |
|  `--timeline-content-gap`   |             `1rem`              | gap between the dot and the content |
|    `--timeline-item-gap`    |            `0.5rem`             | gap between items                   |
| `--timeline-complete-color` |            `#22c55e`            | color of the `complete` status      |
| `--timeline-current-color`  | `var(--color-primary, #3b82f6)` | color of the `current` status       |

### CSS Classes

|            Class            | Description                          |
| :-------------------------: | :----------------------------------- |
|      `.nvp__timeline`       | the timeline                         |
|   `.nvp__timeline__item`    | an item                              |
| `.nvp__timeline__indicator` | the column with the dot and the line |
|    `.nvp__timeline__dot`    | the dot                              |
|  `.nvp__timeline__summary`  | the summary                          |
|  `.nvp__timeline__content`  | the `<:content>` block               |
