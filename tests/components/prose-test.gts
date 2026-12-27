import "#src/components/prose.ts";

import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import axe from "axe-core";

import { Key } from "#src/index.ts";

const THEMES = ["theme-light", "theme-dark"] as const;

function styleOf(selector: string) {
  const element = find(selector);

  if (!element) throw new Error(`${selector} did not render`);

  return getComputedStyle(element);
}

/**
 * An `incomplete` result means that axe could not find the colors,
 * so it is a failure too: the test must not pass without a check.
 */
async function contrastOf(element: Element) {
  const results = await axe.run(element, { runOnly: ["color-contrast"] });

  return results.violations
    .concat(results.incomplete)
    .flatMap((result) => result.nodes)
    .map((node) => `${node.html}: ${node.failureSummary}`);
}

module("prose.css", function (hooks) {
  setupRenderingTest(hooks);

  for (const theme of THEMES) {
    for (const surface of ["", "surface"]) {
      test(`${theme} ${surface}: all text meets 4.5:1`, async function (assert) {
        await render(
          <template>
            <div class={{theme}}>
              <div class={{surface}} style="padding: 1rem">
                <article class="prose">
                  <h2>Heading</h2>
                  <p>
                    Text,
                    <strong>bold</strong>,
                    <a href="#a">link</a>,
                    <code>code</code>,
                    <kbd>K</kbd>
                  </p>
                  <blockquote><p>Quote</p></blockquote>
                  <pre><code>block</code></pre>
                  <figure><figcaption>Caption</figcaption></figure>
                  <table>
                    <thead><tr><th>Header</th></tr></thead>
                    <tbody><tr><td>Cell</td></tr></tbody>
                  </table>
                </article>
              </div>
            </div>
          </template>,
        );

        const prose = find(".prose");

        if (!prose) throw new Error("The article did not render");

        assert.deepEqual(await contrastOf(prose), []);
      });
    }
  }

  test("the text is opaque, so that emoji are not faded", async function (assert) {
    await render(
      <template>
        <article class="prose">
          <p>❤️</p>
          <ol><li>❤️</li></ol>
          <figure><figcaption>❤️</figcaption></figure>
        </article>
      </template>,
    );

    for (const selector of ["p", "li", "figcaption"]) {
      assert.notOk(styleOf(`.prose ${selector}`).color.includes("/"), selector);
    }
  });

  test("it needs no CSS reset", async function (assert) {
    await render(
      <template>
        <article class="prose">
          <p>First</p>
          <hr />
          <blockquote><p>Quote</p></blockquote>
          <figure><figcaption>Caption</figcaption></figure>
          <dl><dt>Term</dt><dd>Description</dd></dl>
          <table>
            <thead><tr><th>Header</th></tr></thead>
            <tbody><tr><td>One</td></tr><tr><td>Two</td></tr></tbody>
          </table>
        </article>
      </template>,
    );

    assert.strictEqual(styleOf(".prose hr").borderTopWidth, "1px");
    assert.strictEqual(styleOf(".prose hr").borderBottomWidth, "0px", "only one line");
    assert.strictEqual(styleOf(".prose blockquote").borderInlineStartStyle, "solid");
    assert.strictEqual(styleOf(".prose blockquote").marginInlineStart, "0px");
    assert.strictEqual(styleOf(".prose figure").marginInlineStart, "0px");
    assert.strictEqual(styleOf(".prose dd").marginInlineStart, "0px");
    assert.strictEqual(styleOf(".prose table").borderCollapse, "collapse");
    assert.strictEqual(styleOf(".prose thead").borderBottomStyle, "solid");
    assert.strictEqual(styleOf(".prose tbody tr").borderBottomStyle, "solid");
  });

  test(".not-prose opts out, with everything in it", async function (assert) {
    await render(
      <template>
        <p class="outside">Text</p>
        <article class="prose">
          <p class="inside">Text</p>
          <div class="not-prose"><div><p class="opted-out">Text</p></div></div>
        </article>
      </template>,
    );

    assert.notStrictEqual(styleOf(".inside").marginBottom, styleOf(".outside").marginBottom);
    assert.strictEqual(styleOf(".opted-out").marginBottom, styleOf(".outside").marginBottom);
  });

  test("a Key and a link that looks like a Button keep their own styles", async function (assert) {
    await render(
      <template>
        <div class="outside">
          <Key>K</Key>
          <a class="nvp__button" href="#a">Go</a>
        </div>
        <article class="prose">
          <Key>K</Key>
          <a class="nvp__button" href="#a">Go</a>
        </article>
      </template>,
    );

    for (const property of ["boxShadow", "fontWeight", "borderRadius"] as const) {
      assert.strictEqual(
        styleOf(".prose .nvp__key")[property],
        styleOf(".outside .nvp__key")[property],
        `Key: ${property}`,
      );
    }

    for (const property of ["textDecorationLine", "fontWeight"] as const) {
      assert.strictEqual(
        styleOf(".prose .nvp__button")[property],
        styleOf(".outside a.nvp__button")[property],
        `Button link: ${property}`,
      );
    }
  });
});
