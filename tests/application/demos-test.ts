import { click, currentURL, find, findAll, visit } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupApplicationTest } from "ember-qunit";

import { colorScheme } from "ember-primitives/color-scheme";

import { DEMOS, urlOf } from "#app/demos.ts";

import { a11yAudit } from "ember-a11y-testing/test-support";

const STORAGE_KEYS = ["nvp.ui/demos/app-layout", "nvp.ui/demos/app-layout/layout"];

const APP_LAYOUT = "/demos/window-container/app-layout";

/**
 * The QUnit report is a second main landmark on the test page, and axe checks the whole document for this rule.
 */
const AXE_OPTIONS = { rules: { "landmark-no-duplicate-main": { enabled: false } } };

const panes = () => findAll(".app-demo [data-pane]").map((pane) => pane.getAttribute("data-pane"));

const paneBox = (pane: string) => {
  const element = find(`.app-demo [data-pane="${pane}"]`);

  if (!element) throw new Error(`No ${pane} pane`);

  return element.getBoundingClientRect();
};

const button = (name: string) => {
  const found = findAll(".app-demo__bar button").find(
    (element) => element.textContent?.trim() === name,
  );

  if (!found) throw new Error(`No button named ${name}`);

  return found;
};

module("Application | Demos", function (hooks) {
  setupApplicationTest(hooks);

  hooks.beforeEach(() => STORAGE_KEYS.forEach((key) => localStorage.removeItem(key)));
  hooks.afterEach(() => STORAGE_KEYS.forEach((key) => localStorage.removeItem(key)));

  for (const demo of DEMOS) {
    test(`${urlOf(demo)} renders with no docs chrome, and passes axe`, async function (assert) {
      await visit(urlOf(demo));

      assert.strictEqual(currentURL(), urlOf(demo));
      assert.dom(".docs-demo-page h1").hasText(demo.title);
      assert.dom(".docs-demo-page__back").hasAttribute("href", demo.docs);
      assert.dom(".nvp__application-shell").doesNotExist("the docs sidebar is not on the page");

      for (const theme of ["dark", "light"] as const) {
        colorScheme.update(theme);
        await a11yAudit("#ember-testing", AXE_OPTIONS);
        assert.ok(true, `no a11y errors in the ${theme} theme`);
      }
    });
  }

  test("the Window Container docs link to the app layout demo", async function (assert) {
    await visit("/Docs/3-layout/window-container");
    await click(`a[href="${APP_LAYOUT}"]`);

    assert.strictEqual(currentURL(), APP_LAYOUT);
    assert.dom(".app-demo").exists();
  });

  test("the app layout starts with a sidebar, and the presets rearrange the panes", async function (assert) {
    await visit(APP_LAYOUT);

    assert.deepEqual(panes(), ["nav", "list", "reader", "contact"]);
    assert.true(paneBox("nav").right <= paneBox("list").left + 1, "the sidebar is on the left");
    assert.true(paneBox("list").right <= paneBox("reader").left + 1, "the list is next to it");
    assert
      .dom('[data-pane="nav"] .app-demo__nav ul')
      .hasStyle({ flexDirection: "column" }, "a tall, narrow tile makes the navigation a sidebar");

    await click(button("Top bar"));

    assert.deepEqual(panes(), ["nav", "list", "reader", "stats"]);
    assert.true(paneBox("nav").bottom <= paneBox("list").top + 1, "the navigation is on top");
    assert
      .dom('[data-pane="nav"] .app-demo__nav ul')
      .hasStyle({ flexDirection: "row" }, "a short, wide tile makes the navigation a top bar");

    await click(button("Focus"));

    assert.deepEqual(panes(), ["nav", "reader"]);
    assert.true(paneBox("nav").right <= paneBox("reader").left + 1, "the rail is on the left");
    assert
      .dom('[data-pane="nav"] .app-demo__label')
      .hasStyle({ position: "absolute" }, "a rail shows only the icons");
  });

  test("a closed pane opens again from the bar, and a message opens the reader", async function (assert) {
    await visit(APP_LAYOUT);

    await click('[data-pane="contact"] .nvp__window__close');

    assert.deepEqual(panes(), ["nav", "list", "reader"]);

    await click(button("Open Contact"));

    assert.deepEqual(panes(), ["nav", "list", "reader", "contact"]);

    await click('[data-pane="reader"] .nvp__window__close');

    const second = findAll(".app-demo__list li button")[1];

    if (!second) throw new Error("Expected a second message");

    await click(second);

    assert.true(panes().includes("reader"), "the reader opened");
    assert.dom('[data-pane="reader"] h3').hasText("Numbers for the weekly review");
  });

  test("the folders filter the list, and archive moves a message", async function (assert) {
    await visit(APP_LAYOUT);

    assert.dom(".app-demo__list li").exists({ count: 6 });

    await click('[data-pane="reader"] .app-demo__actions button:nth-child(2)');

    assert.dom(".app-demo__list li").exists({ count: 5 });

    const archive = findAll(".app-demo__nav button").find((element) =>
      element.textContent?.includes("Archive"),
    );

    if (!archive) throw new Error("Expected the Archive folder");

    await click(archive);

    assert.dom(".app-demo__list li").exists({ count: 1 });
    assert.dom(".app-demo__list li").includesText("The new layout ships on Friday");
  });
});
