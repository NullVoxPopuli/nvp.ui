import {
  click,
  currentURL,
  fillIn,
  find,
  findAll,
  triggerKeyEvent,
  visit,
} from "@ember/test-helpers";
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

const launcher = (name: string) => {
  const found = findAll(".app-demo__nav button").find(
    (element) => element.textContent?.trim() === name,
  );

  if (!found) throw new Error(`No ${name} in the navigation`);

  return found;
};

const filter = (list: number, name: string) => {
  const buttons = findAll('[data-pane="list"]')[list]?.querySelectorAll(
    ".app-demo__filters button",
  );
  const found = Array.from(buttons ?? []).find((element) => element.textContent?.includes(name));

  if (!found) throw new Error(`No ${name} filter in list ${list}`);

  return found;
};

const button = (name: string, within = ".app-demo__bar") => {
  const found = findAll(`${within} button`).find((element) => element.textContent?.trim() === name);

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

  test("each icon in the navigation opens a new window", async function (assert) {
    await visit(APP_LAYOUT);

    await click('[data-pane="contact"] .nvp__window__close');

    assert.deepEqual(panes(), ["nav", "list", "reader"]);

    await click(launcher("Contact"));
    await click(launcher("New draft"));
    await click(launcher("New draft"));
    await click(launcher("Messages"));

    assert.deepEqual(
      panes().sort(),
      ["contact", "draft", "draft", "list", "list", "nav", "reader"],
      "each click is a new window",
    );
    assert.deepEqual(
      findAll('[data-pane="draft"] .nvp__window__title')
        .map((title) => title.textContent?.trim())
        .sort(),
      ["Draft 1", "Draft 2"],
      "each draft is a new window",
    );
  });

  test("each message opens in its own window, and an open message gets the focus", async function (assert) {
    await visit(APP_LAYOUT);

    const titles = () =>
      findAll('[data-pane="reader"] .nvp__window__title')
        .map((title) => title.textContent?.trim())
        .sort();
    const message = (subject: string) => {
      const found = findAll(".app-demo__list li button").find((element) =>
        element.textContent?.includes(subject),
      );

      if (!found) throw new Error(`No message ${subject}`);

      return found;
    };

    assert.deepEqual(titles(), ["The new layout ships on Friday"]);

    await click(message("Numbers for the weekly review"));
    await click(message("Lunch on Thursday?"));

    assert.deepEqual(
      titles(),
      ["Lunch on Thursday?", "Numbers for the weekly review", "The new layout ships on Friday"],
      "a new message does not take the place of an open one",
    );
    assert.dom(message("Lunch on Thursday?")).hasAttribute("data-open");

    await click(message("Numbers for the weekly review"));

    assert.strictEqual(titles().length, 3, "an open message does not open again");
    assert
      .dom(document.activeElement?.closest("[data-pane]") ?? null)
      .hasAttribute("data-pane", "reader", "its window has the focus");
    assert.dom('[data-pane="contact"] .app-demo__from').hasText("Bo Lindqvist");

    await click(launcher("Messages"));

    const lists = findAll('[data-pane="list"]');
    const dana = Array.from(lists[1]?.querySelectorAll(".app-demo__list li button") ?? []).find(
      (element) => element.textContent?.includes("Dana Ruiz"),
    );

    assert.strictEqual(lists.length, 2);

    if (!dana) throw new Error("Expected Dana Ruiz in the second list");

    await click(dana);

    assert.strictEqual(titles().length, 4, "the second list opens its own message window");
  });

  test("each list has its own filters, and the filters add up", async function (assert) {
    await visit(APP_LAYOUT);

    const first = () => findAll('[data-pane="list"]')[0];

    assert.dom(".app-demo__list li", first()).exists({ count: 6 });

    await click('[data-pane="reader"] .app-demo__actions button:nth-child(2)');

    assert.dom(".app-demo__list li", first()).exists({ count: 5 }, "archive moves a message");
    assert.false(panes().includes("reader"), "the archived message closes its window");

    await click(filter(0, "Archive"));

    assert.dom(".app-demo__list li", first()).exists({ count: 6 }, "Inbox and Archive");
    assert.dom(".nvp__window__title", first()).hasText("Inbox, Archive");

    await click(filter(0, "Inbox"));

    assert.dom(".app-demo__list li", first()).exists({ count: 1 });
    assert.dom(".app-demo__list li", first()).includesText("The new layout ships on Friday");

    await click(launcher("Messages"));

    const listTitled = (title: string) =>
      findAll('[data-pane="list"]').find(
        (list) => list.querySelector(".nvp__window__title")?.textContent?.trim() === title,
      );

    assert.strictEqual(findAll('[data-pane="list"]').length, 2);
    assert
      .dom(".app-demo__list li", listTitled("Archive"))
      .exists({ count: 1 }, "the first list keeps its filter");
    assert
      .dom(".app-demo__list li", listTitled("Inbox"))
      .exists({ count: 5 }, "the new list starts at Inbox");
  });

  test("a draft saves to Drafts, and the navigation opens again from the bar", async function (assert) {
    await visit(APP_LAYOUT);

    await click(launcher("New draft"));
    await fillIn('[data-pane="draft"] input:not([type="email"])', "Plans for Monday");
    await click(button("Save to Drafts", '[data-pane="draft"]'));

    assert.false(panes().includes("draft"), "the draft window closes");

    await click(filter(0, "Inbox"));
    await click(filter(0, "Drafts"));

    assert.dom(".app-demo__list li").exists({ count: 2 });
    assert.dom(".app-demo__list").includesText("Plans for Monday");

    await triggerKeyEvent('[data-pane="nav"]', "keydown", "Escape");

    assert.false(panes().includes("nav"));

    await click(button("Open Navigation"));

    assert.true(panes().includes("nav"));
  });
});
