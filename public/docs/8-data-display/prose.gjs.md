# Prose

Typography for text that has no classes of its own, such as rendered markdown. Everything inside an element with the `prose` class gets readable sizes, spacing, and lists, in colors that follow the theme.

It's only CSS, so there is no component to render. Import it once, and add the class:

```js
import "nvp.ui/prose";
```

Or, from a stylesheet, in an app that already uses a component from nvp.ui (the colors come from the same variables):

```css
@import "nvp.ui/prose.css";
```

The demo below is in a shadow root, because this site has its own styles for text.

```gjs live preview no-shadow
import "nvp.ui/prose";
import { Shadowed } from "ember-primitives/components/shadowed";

<template>
  <Shadowed @includeStyles={{true}}>
    <article class="prose">
      <h2>A field guide to tents</h2>
      <p>
        A tent has
        <strong>one job</strong>, and it's to stay up. Read
        <a href="#prose">the instructions</a>
        before it gets dark, and press
        <kbd>Esc</kbd>
        if you can't find the
        <code>poles</code>.
      </p>
      <blockquote>
        <p>It was in the car the whole time.</p>
      </blockquote>
      <h3>What to pack</h3>
      <ul>
        <li>The tent</li>
        <li>
          Pegs
          <ol>
            <li>The straight ones</li>
            <li>The bent ones</li>
          </ol>
        </li>
      </ul>
      <pre><code>pitch(tent, &#123; before: "sunset" &#125;);</code></pre>
      <table>
        <thead>
          <tr><th>Season</th><th>Sleeps</th></tr>
        </thead>
        <tbody>
          <tr><td>Summer</td><td>4</td></tr>
          <tr><td>Winter</td><td>2, closely</td></tr>
        </tbody>
      </table>
      <hr />
      <p>Now go outside.</p>
    </article>
  </Shadowed>
</template>
```

## Opting out

Everything inside an element with the `not-prose` class is left alone. Use it around components that bring their own styles, like a [Table](/Docs/8-data-display/table).

```html
<article class="prose">
  <p>This is prose.</p>
  <div class="not-prose">
    <p>This isn't.</p>
  </div>
</article>
```

## Changing it

Each rule has the specificity of one class, so your own styles win easily. The colors are variables, which can be set along with the class:

```css
.my-article.prose {
  --prose-links: var(--color-primary);
  max-width: none;
}
```

| Variable                | Used for                              |
| ----------------------- | ------------------------------------- |
| `--prose-body`          | text                                  |
| `--prose-headings`      | headings, table headers, and `<dt>`   |
| `--prose-links`         | links                                 |
| `--prose-bold`          | `<strong>`                            |
| `--prose-counters`      | the numbers of an ordered list        |
| `--prose-bullets`       | the bullets of an unordered list      |
| `--prose-hr`            | `<hr>`                                |
| `--prose-quotes`        | the text of a quote                   |
| `--prose-quote-borders` | the line next to a quote              |
| `--prose-captions`      | `<figcaption>`                        |
| `--prose-kbd`           | the text of `<kbd>`                   |
| `--prose-kbd-shadows`   | the edge of `<kbd>`                   |
| `--prose-code`          | inline code                           |
| `--prose-pre-code`      | the text of a code block              |
| `--prose-pre-bg`        | the background of a code block        |
| `--prose-th-borders`    | the line under the header of a table  |
| `--prose-td-borders`    | the lines between the rows of a table |
