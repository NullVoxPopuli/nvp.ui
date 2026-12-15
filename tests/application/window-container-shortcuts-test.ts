import { click, findAll, triggerEvent, visit, waitFor } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupApplicationTest } from "ember-qunit";

const PAGE = "/Docs/3-layout/window-container";
const STORAGE_KEY = "nvp.ui/window-container-demo/keys";
const DVORAK = new Map([
  ["KeyI", "c"],
  ["KeyJ", "h"],
  ["KeyK", "t"],
  ["KeyL", "n"],
]);

const directions = () =>
  findAll(".keys-demo__keys dd:first-of-type .nvp__key").map((key) => key.textContent.trim());

const titles = () =>
  findAll(".keys-demo .nvp__window__title").map((title) => title.textContent.trim());

const orientations = () =>
  findAll(".keys-demo .nvp__window-container__split").map((split) =>
    split.getAttribute("data-orientation"),
  );

const notesIn = (title: string) => `.keys-demo textarea[aria-label="Notes in ${title}"]`;

/**
 * The browser keeps its own layout map, so each test sets the one it needs.
 */
function layoutMap(map: Map<string, string> | undefined) {
  Object.defineProperty(navigator, "keyboard", {
    configurable: true,
    value: map ? { getLayoutMap: () => Promise.resolve(map) } : undefined,
  });
}

async function visitDemo() {
  await visit(PAGE);
  await waitFor(".keys-demo .nvp__window");
}

module("Application | Window container shortcuts", function (hooks) {
  setupApplicationTest(hooks);

  hooks.beforeEach(() => localStorage.removeItem(STORAGE_KEY));
  hooks.afterEach(() => {
    localStorage.removeItem(STORAGE_KEY);
    Reflect.deleteProperty(navigator, "keyboard");
  });

  test("the direction hints are QWERTY when the browser does not tell the layout", async function (assert) {
    layoutMap(undefined);
    await visitDemo();

    assert.deepEqual(directions(), ["I", "J", "K", "L"]);
  });

  test("the direction hints show the letters of the layout map", async function (assert) {
    layoutMap(DVORAK);
    await visitDemo();

    assert.deepEqual(directions(), ["C", "H", "T", "N"]);
  });

  test("a key press anywhere on the page wins over the layout map, and is remembered", async function (assert) {
    layoutMap(new Map([["KeyI", "i"]]));
    await visitDemo();

    assert.deepEqual(directions(), ["I", "J", "K", "L"], "the map says QWERTY");

    await triggerEvent(document.body, "keydown", { code: "KeyI", key: "c" });
    await triggerEvent(document.body, "keydown", { code: "KeyL", key: "n", metaKey: true });

    assert.deepEqual(
      directions(),
      ["C", "J", "K", "N"],
      "Super does not change the letter off a Mac",
    );

    await visit("/");
    await visitDemo();

    assert.deepEqual(
      directions(),
      ["C", "J", "K", "N"],
      "the next visit starts from the key presses",
    );
  });

  test("Super with a direction moves the focus, Shift moves the window, and R rotates", async function (assert) {
    layoutMap(undefined);
    await visitDemo();

    assert.deepEqual(titles(), ["One", "Two", "Three"]);
    assert.deepEqual(orientations(), ["horizontal", "vertical"], "One | (Two over Three)");

    await click(notesIn("One"));
    await triggerEvent(notesIn("One"), "keydown", { code: "KeyL", key: "l", metaKey: true });

    assert.dom(notesIn("Two")).isFocused("Super + L puts the focus in the window on the right");

    await triggerEvent(notesIn("Two"), "keydown", {
      code: "KeyJ",
      key: "J",
      metaKey: true,
      shiftKey: true,
    });

    assert.deepEqual(titles(), ["Two", "One", "Three"], "Super + Shift + J moves Two past One");
    assert.deepEqual(orientations(), ["horizontal", "horizontal"]);
    assert.dom(notesIn("Two")).isFocused();

    await triggerEvent(notesIn("Two"), "keydown", { code: "KeyR", key: "r", metaKey: true });

    assert.deepEqual(orientations(), ["horizontal", "vertical"], "Super + R puts Two above One");
    assert.deepEqual(titles(), ["Two", "One", "Three"]);
  });

  test("the shortcuts go by the place of a key, and R goes by its letter", async function (assert) {
    layoutMap(DVORAK);
    await visitDemo();
    await click(notesIn("One"));

    /**
     * On Dvorak, the key in the place of L types "n".
     */
    await triggerEvent(notesIn("One"), "keydown", { code: "KeyL", key: "n", metaKey: true });

    assert.dom(notesIn("Two")).isFocused();

    /**
     * On Dvorak, R is in the place of O.
     */
    await triggerEvent(notesIn("Two"), "keydown", { code: "KeyO", key: "r", metaKey: true });

    assert.deepEqual(orientations(), ["horizontal", "horizontal"], "Three | Two");
    assert.deepEqual(titles(), ["One", "Three", "Two"]);
  });
});
