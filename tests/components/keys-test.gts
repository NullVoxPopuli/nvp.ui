import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Key, KeyCombo, Shortcuts } from "#src/index.ts";

const isMac = navigator.userAgent.includes("Mac OS");

module("Key", function (hooks) {
  setupRenderingTest(hooks);

  test("renders a styled kbd with the label", async function (assert) {
    await render(
      <template>
        <Key data-test-key>Esc</Key>
      </template>,
    );

    assert.dom("kbd").exists({ count: 1 });
    assert.dom("kbd").hasClass("nvp__key");
    assert.dom("kbd").hasText("Esc");
    assert.dom("kbd").hasAttribute("data-test-key");
    assert.dom("kbd").hasStyle({ display: "inline-block", whiteSpace: "nowrap" });
  });

  test("sits inline in a sentence and scales with the text", async function (assert) {
    await render(
      <template>
        <p style="font-size: 20px">Press <Key>Z</Key> to undo.</p>
      </template>,
    );

    assert.dom("p").hasText("Press Z to undo.");
    /**
     * The key is 0.8em of the text it sits in.
     */
    assert.dom("kbd").hasStyle({ fontSize: "16px" });
  });

  test("a parent sets the size of its keys with --key-* variables", async function (assert) {
    await render(
      <template>
        <div style="--key-font-size: 10px; --key-text-transform: uppercase">
          <Key>esc</Key>
        </div>
      </template>,
    );

    assert.dom("kbd").hasStyle({ fontSize: "10px", textTransform: "uppercase" });
  });

  test("uses the font of the text, and a narrow letter makes a square cap", async function (assert) {
    await render(
      <template>
        <p style="font-family: serif">Press <Key>I</Key> to see the info.</p>
      </template>,
    );

    /**
     * Not the monospace font of the browser default for kbd.
     */
    assert.dom("kbd").hasStyle({ fontFamily: "serif" });

    const box = document.querySelector("kbd")?.getBoundingClientRect() ?? new DOMRect();

    assert.true(
      Math.abs(box.width - box.height) < 0.5,
      `width ${box.width} is the height ${box.height}`,
    );
  });

  test("does not make the line taller", async function (assert) {
    await render(
      <template>
        <p data-plain style="font-size: 16px; line-height: 1.5">Press Z to undo.</p>
        <p data-key style="font-size: 16px; line-height: 1.5">Press <Key>Z</Key> to undo.</p>
        <p data-combo style="font-size: 16px; line-height: 1.5">
          Press
          <KeyCombo @keys="Ctrl+Shift+Z" />
          to redo.
        </p>
      </template>,
    );

    const height = (selector: string) =>
      document.querySelector(selector)?.getBoundingClientRect().height;

    assert.strictEqual(height("[data-key]"), height("[data-plain]"));
    assert.strictEqual(height("[data-combo]"), height("[data-plain]"));
  });
});

module("KeyCombo", function (hooks) {
  setupRenderingTest(hooks);

  test("splits a string on + into one key each", async function (assert) {
    await render(<template><KeyCombo @keys="Ctrl+Shift+Z" /></template>);

    assert.dom(".nvp__key-combo").exists();
    assert.dom(".nvp__key-combo kbd").exists({ count: 3 });
    assert.dom(".nvp__key-combo").hasText("Ctrl + Shift + Z");
  });

  test("an array keeps the + key as a key", async function (assert) {
    const keys = ["Ctrl", "+"];

    await render(<template><KeyCombo @keys={{keys}} /></template>);

    assert.dom(".nvp__key-combo kbd").exists({ count: 2 });
    assert.dom(".nvp__key-combo kbd:last-of-type").hasText("+");
  });

  test("@mac shows on a Mac, @keys elsewhere", async function (assert) {
    await render(<template><KeyCombo @keys="Ctrl+Z" @mac="⌘+Z" /></template>);

    assert.dom(".nvp__key-combo").hasText(isMac ? "⌘ + Z" : "Ctrl + Z");
  });

  test("the keys of a combo get the keycap style", async function (assert) {
    await render(<template><KeyCombo @keys="Ctrl+Z" /></template>);

    for (const kbd of document.querySelectorAll(".nvp__key-combo kbd")) {
      assert.dom(kbd).hasStyle({ borderTopStyle: "solid", textAlign: "center" });
    }
  });
});

module("Shortcuts", function (hooks) {
  setupRenderingTest(hooks);

  test("renders a description list, one dt and one dd per shortcut", async function (assert) {
    await render(
      <template>
        <Shortcuts aria-label="Keyboard shortcuts" as |s|>
          <s.Item @keys="K">Play or pause</s.Item>
          <s.Item @keys="Ctrl+Shift+Z" @mac="⌘+Shift+Z">Redo</s.Item>
        </Shortcuts>
      </template>,
    );

    assert.dom("dl.nvp__shortcuts").hasAttribute("aria-label", "Keyboard shortcuts");
    assert.dom("dl > div").exists({ count: 2 });
    assert.dom("dl > div > dt").exists({ count: 2 });
    assert.dom("dl > div > dd").exists({ count: 2 });

    assert.dom("dl > div:nth-child(1) dt").hasText("K");
    assert.dom("dl > div:nth-child(1) dd").hasText("Play or pause");
    assert.dom("dl > div:nth-child(2) dt").hasText(isMac ? "⌘ + Shift + Z" : "Ctrl + Shift + Z");
    assert.dom("dl > div:nth-child(2) dd").hasText("Redo");
  });

  test("the keys block replaces @keys", async function (assert) {
    await render(
      <template>
        <Shortcuts as |s|>
          <s.Item>
            <:keys><Key>1</Key> to <Key>9</Key></:keys>
            <:default>Go back that many seconds</:default>
          </s.Item>
        </Shortcuts>
      </template>,
    );

    assert.dom("dt").hasText("1 to 9");
    assert.dom("dt kbd").exists({ count: 2 });
    assert.dom("dd").hasText("Go back that many seconds");
  });
});
