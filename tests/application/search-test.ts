import {
  click,
  currentURL,
  fillIn,
  find,
  triggerKeyEvent,
  visit,
  waitFor,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupApplicationTest } from "ember-qunit";

const DIALOG = "dialog.kolay__search";
const INPUT = ".kolay__search__input";
const RESULT = ".kolay__search__result";

/**
 * The command palette in ember-primitives picks the modifier from the user agent.
 * Playwright's Linux WebKit sends a Mac user agent but a Linux `navigator.platform`.
 */
function isMac() {
  return navigator.userAgent.includes("Mac OS");
}

module("Application | Search", function (hooks) {
  setupApplicationTest(hooks);

  test("Ctrl+K opens the search and Close closes it", async function (assert) {
    await visit("/Docs/6-actions/button");

    assert.dom(DIALOG).isNotVisible();

    await triggerKeyEvent(
      document,
      "keydown",
      "K",
      isMac() ? { metaKey: true } : { ctrlKey: true },
    );

    assert.dom(DIALOG).isVisible();
    assert.dom(INPUT).isFocused();

    await click(".kolay__search__close");

    assert.dom(DIALOG).isNotVisible();
  });

  test("a result goes to its page", async function (assert) {
    await visit("/");

    await click(".docs-search");

    assert.dom(INPUT).isFocused();

    await fillIn(INPUT, "pagination");
    await waitFor(RESULT);

    const href = find(RESULT)?.getAttribute("href");

    assert.ok(href?.includes("pagination"), `the first result is ${href}`);

    await triggerKeyEvent(INPUT, "keydown", "Enter");

    assert.strictEqual(currentURL(), href);
    assert.dom(DIALOG).isNotVisible();
  });
});
