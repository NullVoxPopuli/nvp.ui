import { trackedArray } from "@ember/reactive/collections";
import { click, findAll, render, rerender, triggerEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Window, WindowContainer, WindowShortcutHints, windowShortcuts } from "#src/index.ts";

const STORAGE_KEY = "nvp.ui/keyboard-layout";

const DVORAK = new Map([
  ["KeyI", "c"],
  ["KeyJ", "h"],
  ["KeyK", "t"],
  ["KeyL", "n"],
]);

const directions = () =>
  findAll(".nvp__window-shortcut-hints dd:first-of-type .nvp__key").map((key) =>
    key.textContent?.trim(),
  );

const titles = () => findAll(".nvp__window__title").map((title) => title.textContent?.trim());

const orientations = () =>
  findAll(".nvp__window-container__split").map((split) => split.getAttribute("data-orientation"));

const notesIn = (title: string) => `textarea[aria-label="Notes in ${title}"]`;

/**
 * The browser keeps its own layout map, so each test sets the one it needs.
 */
function layoutMap(map: Map<string, string> | undefined) {
  Object.defineProperty(navigator, "keyboard", {
    configurable: true,
    value: map ? { getLayoutMap: () => Promise.resolve(map) } : undefined,
  });
}

/**
 * The layout map answers in a promise.
 */
async function hints() {
  await render(<template><WindowShortcutHints aria-label="Window shortcuts" /></template>);
  await Promise.resolve();
  await rerender();
}

/**
 * One | Two | Three, side by side.
 */
async function threeWindows() {
  const notes = trackedArray(["One", "Two"]);

  await render(
    <template>
      <WindowContainer @windows={{notes}} style="width: 900px; height: 300px" as |note tile|>
        <Window @title={{note}} {{windowShortcuts tile}}>
          <textarea aria-label="Notes in {{note}}"></textarea>
        </Window>
      </WindowContainer>
    </template>,
  );

  notes.push("Three");
  await rerender();
}

const press = (title: string, options: KeyboardEventInit) =>
  triggerEvent(notesIn(title), "keydown", { altKey: true, ...options });

module("windowShortcuts and WindowShortcutHints", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(() => localStorage.removeItem(STORAGE_KEY));
  hooks.afterEach(() => {
    localStorage.removeItem(STORAGE_KEY);
    Reflect.deleteProperty(navigator, "keyboard");
  });

  test("the hints are QWERTY when the browser does not tell the layout", async function (assert) {
    layoutMap(undefined);
    await hints();

    assert.dom(".nvp__window-shortcut-hints").hasTagName("dl");
    assert.deepEqual(directions(), ["I", "J", "K", "L"]);
    assert
      .dom(".nvp__window-shortcut-hints dd:first-of-type")
      .hasText("I - up, J - left, K - down, L - right");
  });

  test("the hints show the letters of the layout map", async function (assert) {
    layoutMap(DVORAK);
    await hints();

    assert.deepEqual(directions(), ["C", "H", "T", "N"]);
  });

  test("a key press anywhere wins over the layout map, and is remembered", async function (assert) {
    layoutMap(new Map([["KeyI", "i"]]));
    await hints();

    assert.deepEqual(directions(), ["I", "J", "K", "L"], "the map says QWERTY");

    await triggerEvent(document.body, "keydown", { code: "KeyI", key: "c" });
    await triggerEvent(document.body, "keydown", { code: "KeyL", key: "n", metaKey: true });

    assert.deepEqual(
      directions(),
      ["C", "J", "K", "N"],
      "Super does not change the letter off a Mac",
    );

    await triggerEvent(document.body, "keydown", { code: "KeyK", key: "˚", altKey: true });

    assert.deepEqual(
      directions(),
      ["C", "J", "K", "N"],
      "Alt can change the character, so it does not count",
    );

    await render(<template></template>);
    await hints();

    assert.deepEqual(
      directions(),
      ["C", "J", "K", "N"],
      "the next render starts from the key presses",
    );
  });

  test("Alt and a direction key moves the focus", async function (assert) {
    await threeWindows();
    await click(notesIn("One"));
    await press("One", { code: "KeyL", key: "l" });

    assert.dom(notesIn("Two")).isFocused();

    await press("Two", { code: "KeyL", key: "l" });

    assert.dom(notesIn("Three")).isFocused();

    await press("Three", { code: "KeyL", key: "l" });

    assert.dom(notesIn("Three")).isFocused("with no window there, the focus stays");
  });

  test("Alt, Shift, and a direction key moves the window", async function (assert) {
    await threeWindows();
    await click(notesIn("One"));
    await press("One", { code: "KeyL", key: "L", shiftKey: true });

    assert.deepEqual(titles(), ["Two", "One", "Three"]);
    assert.dom(notesIn("One")).isFocused();
  });

  test("Alt and R rotates the split of the window", async function (assert) {
    await threeWindows();
    await click(notesIn("Two"));
    await press("Two", { code: "KeyR", key: "r" });

    assert.deepEqual(orientations(), ["horizontal", "vertical"], "Two above Three");
    assert.deepEqual(titles(), ["One", "Two", "Three"]);
  });

  test("the directions go by the place of a key, and R by its letter", async function (assert) {
    await threeWindows();
    await click(notesIn("One"));

    /**
     * On Dvorak, the key in the place of L types "n", and R is in the place of O.
     */
    await press("One", { code: "KeyL", key: "n" });

    assert.dom(notesIn("Two")).isFocused();

    await press("Two", { code: "KeyO", key: "r" });

    assert.deepEqual(orientations(), ["horizontal", "vertical"]);
  });

  test("on a Mac, Option and R goes by the letter that the hints learned", async function (assert) {
    Object.defineProperty(navigator, "platform", { configurable: true, value: "MacIntel" });
    layoutMap(
      new Map([
        ["KeyO", "r"],
        ["KeyR", "p"],
      ]),
    );

    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowShortcutHints aria-label="Window shortcuts" />
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note tile|>
          <Window @title={{note}} {{windowShortcuts tile}}>
            <textarea aria-label="Notes in {{note}}"></textarea>
          </Window>
        </WindowContainer>
      </template>,
    );
    await Promise.resolve();
    await click(notesIn("One"));

    /**
     * Option and the key of R types "®". On Dvorak, that key is P.
     */
    await press("One", { code: "KeyR", key: "®" });

    assert.deepEqual(orientations(), ["horizontal"], "P does not rotate");

    await press("One", { code: "KeyO", key: "ø" });

    assert.deepEqual(orientations(), ["vertical"], "R, in the place of O, rotates");

    Reflect.deleteProperty(navigator, "platform");
  });

  test("keys without Alt, or with another modifier, do nothing", async function (assert) {
    await threeWindows();
    await click(notesIn("One"));
    await press("One", { code: "KeyL", key: "l", altKey: false, metaKey: true });
    await press("One", { code: "KeyL", key: "l", metaKey: true });
    await press("One", { code: "KeyL", key: "l", ctrlKey: true });

    assert.dom(notesIn("One")).isFocused();
    assert.deepEqual(titles(), ["One", "Two", "Three"]);
  });
});
