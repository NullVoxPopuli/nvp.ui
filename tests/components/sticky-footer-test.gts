import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { StickyFooter } from "#src/index.ts";

function element(selector: string): HTMLElement {
  const found = find(selector);

  if (!(found instanceof HTMLElement)) throw new Error(`Nothing matches ${selector}`);

  return found;
}

module("StickyFooter", function (hooks) {
  setupRenderingTest(hooks);

  test("the content comes first, then a footer with its two sides", async function (assert) {
    await render(
      <template>
        <StickyFooter data-test-layout>
          <:content><main>Page</main></:content>
          <:left><span data-test-left>Made by me</span></:left>
          <:right><a href="#source" data-test-right>Source</a></:right>
        </StickyFooter>
      </template>,
    );

    assert.dom("[data-test-layout]").hasClass("nvp__sticky-footer");
    assert.dom("main").hasText("Page");
    assert.dom("footer .nvp__sticky-footer__left [data-test-left]").hasText("Made by me");
    assert.dom("footer .nvp__sticky-footer__right [data-test-right]").hasText("Source");
    assert.true(
      Boolean(
        element("main").compareDocumentPosition(element("footer")) &
        Node.DOCUMENT_POSITION_FOLLOWING,
      ),
      "the footer is after the content",
    );
  });

  /**
   * Offsets, not client rects, because the test container is scaled.
   */
  test("with short content, the footer is at the bottom of the layout", async function (assert) {
    await render(
      <template>
        <div style="--sticky-footer-min-height: 400px">
          <StickyFooter>
            <:content><p>Short</p></:content>
            <:right><span>Links</span></:right>
          </StickyFooter>
        </div>
      </template>,
    );

    const layout = element(".nvp__sticky-footer");
    const footer = element("footer");

    assert.strictEqual(layout.offsetHeight, 400, "the layout fills the min height");
    assert.strictEqual(
      footer.offsetTop + footer.offsetHeight,
      layout.offsetTop + layout.offsetHeight,
      "the footer is at its bottom",
    );
  });

  test("with long content, the page scrolls, not the layout", async function (assert) {
    await render(
      <template>
        <div style="--sticky-footer-min-height: 100px">
          <StickyFooter>
            <:content><div style="height: 300px">Long</div></:content>
            <:right><span>Links</span></:right>
          </StickyFooter>
        </div>
      </template>,
    );

    const layout = element(".nvp__sticky-footer");

    assert.strictEqual(layout.scrollHeight, layout.clientHeight, "the layout does not scroll");
    assert.true(
      element("footer").offsetTop >= layout.offsetTop + 300,
      "the footer is after the content",
    );
  });

  test("an empty side takes no space", async function (assert) {
    await render(
      <template>
        <StickyFooter>
          <:content><p>Page</p></:content>
          <:right><span>Links</span></:right>
        </StickyFooter>
      </template>,
    );

    assert.strictEqual(getComputedStyle(element(".nvp__sticky-footer__left")).display, "none");
  });
});
