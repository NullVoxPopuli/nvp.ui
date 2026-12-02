import { on } from "@ember/modifier";
import { click, find, render, settled, triggerEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button, Dialog } from "#src/index.ts";

function dialogElement() {
  const element = find("dialog");

  if (!(element instanceof HTMLDialogElement)) throw new Error("No <dialog> rendered");

  return element;
}

function element(selector: string) {
  const found = find(selector);

  if (!found) throw new Error(`Nothing matches ${selector}`);

  return found;
}

/**
 * The browser fires `close` in a later task, not during `close()`.
 */
/**
 * The DOM types have `requestClose()` from TypeScript 5.9 on.
 * CI also type-checks with TypeScript 5.7 and 5.8.
 */
interface RequestCloseDialog extends HTMLDialogElement {
  requestClose(returnValue?: string): void;
}

async function closeOf(dialog: HTMLDialogElement, action: () => unknown) {
  const closed = new Promise((resolve) => {
    dialog.addEventListener("close", resolve, { once: true });
  });

  await action();
  await closed;
  await settled();
}

async function drag(from: { x: number; y: number }, by: { x: number; y: number }) {
  const handle = ".nvp__dialog__title-bar";
  const pointer = { pointerId: 1, button: 0, isPrimary: true };

  await triggerEvent(handle, "pointerdown", { ...pointer, clientX: from.x, clientY: from.y });
  await triggerEvent(handle, "pointermove", {
    ...pointer,
    clientX: from.x + by.x,
    clientY: from.y + by.y,
  });
  await triggerEvent(handle, "pointerup", {
    ...pointer,
    clientX: from.x + by.x,
    clientY: from.y + by.y,
  });
}

function titleBarCenter() {
  const rect = element(".nvp__dialog__title").getBoundingClientRect();

  return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 };
}

module("Dialog", function (hooks) {
  setupRenderingTest(hooks);

  test("opens as a modal, named by its title, with focus inside", async function (assert) {
    await render(
      <template>
        <Dialog as |d|>
          <button type="button" id="trigger" {{d.focusOnClose}} {{on "click" d.open}}>
            Share
          </button>

          <d.Dialog @title="Share">
            <:default>
              <p>Copy the link.</p>
            </:default>

            <:footer>
              <Button>Done</Button>
            </:footer>
          </d.Dialog>
        </Dialog>
      </template>,
    );

    assert.dom("dialog").doesNotHaveAttribute("open");

    await click("#trigger");

    const dialog = dialogElement();

    assert.dom(dialog).hasAttribute("open");
    assert.true(dialog.matches(":modal"), "showModal was used");

    const titleId = element(".nvp__dialog__title").id;

    assert.dom(".nvp__dialog__title").hasTagName("h2");
    assert.dom(".nvp__dialog__title").hasText("Share");
    assert.dom(dialog).hasAria("labelledby", titleId);
    assert.dom(".nvp__dialog__body").hasText("Copy the link.");
    assert.dom(".nvp__dialog__footer").hasText("Done");
    assert.dom(".nvp__dialog__close").hasAria("label", "Close");
    assert.dom(".nvp__dialog__close").isFocused("focus moves into the dialog");
  });

  test("the close button closes it, and focus goes back to the trigger", async function (assert) {
    const closed = (returnValue: string) => assert.step(`closed "${returnValue}"`);

    await render(
      <template>
        <Dialog @onClose={{closed}} as |d|>
          <button type="button" id="trigger" {{d.focusOnClose}} {{on "click" d.open}}>
            Open
          </button>

          <d.Dialog @title="Settings" @closeLabel="Close settings">
            <p>Open: {{d.isOpen}}</p>
          </d.Dialog>
        </Dialog>
      </template>,
    );

    await click("#trigger");
    assert.dom(".nvp__dialog__body").hasText("Open: true");

    await closeOf(dialogElement(), () => click(".nvp__dialog__close"));

    assert.dom("dialog").doesNotHaveAttribute("open");
    assert.dom(".nvp__dialog__close").hasAria("label", "Close settings");
    assert.verifySteps(['closed ""']);
    assert.dom("#trigger").isFocused();
  });

  test("a cancel request, as Escape sends, closes it", async function (assert) {
    const closed = () => assert.step("closed");

    await render(
      <template>
        <Dialog @onClose={{closed}} as |d|>
          <button type="button" id="trigger" {{d.focusOnClose}} {{on "click" d.open}}>
            Open
          </button>

          <d.Dialog @title="Settings" />
        </Dialog>
      </template>,
    );

    await click("#trigger");

    /**
     * Escape runs the "request close" steps of the dialog.
     * A synthetic keydown does not, so the test starts them directly.
     */
    const dialog = dialogElement() as RequestCloseDialog;

    await closeOf(dialog, () => dialog.requestClose());

    assert.dom("dialog").doesNotHaveAttribute("open");
    assert.verifySteps(["closed"]);
    assert.dom("#trigger").isFocused();
  });

  test("the footer block can close it", async function (assert) {
    await render(
      <template>
        <Dialog as |d|>
          <button type="button" id="trigger" {{on "click" d.open}}>Open</button>

          <d.Dialog @title="Share">
            <:default>Body</:default>
            <:footer as |f|>
              <Button id="done" @onClick={{f.close}}>Done</Button>
            </:footer>
          </d.Dialog>
        </Dialog>
      </template>,
    );

    await click("#trigger");
    await click("#done");

    assert.dom("dialog").doesNotHaveAttribute("open");
  });

  test("no footer block, no footer", async function (assert) {
    await render(
      <template>
        <Dialog @open={{true}} as |d|>
          <d.Dialog @title="Share">Body</d.Dialog>
        </Dialog>
      </template>,
    );

    assert.dom("dialog").hasAttribute("open");
    assert.dom(".nvp__dialog__footer").doesNotExist();
  });

  test("a drag on the title bar moves it, inside the viewport", async function (assert) {
    await render(
      <template>
        <Dialog as |d|>
          <button type="button" id="trigger" {{on "click" d.open}}>Open</button>

          <d.Dialog @title="Share">Body</d.Dialog>
        </Dialog>
      </template>,
    );

    await click("#trigger");

    const dialog = dialogElement();
    const before = dialog.getBoundingClientRect();

    assert.dom(dialog).hasAttribute("data-draggable");

    await drag(titleBarCenter(), { x: 20, y: 10 });

    assert.strictEqual(dialog.style.translate, "20px 10px");
    assert.dom(dialog).doesNotHaveAttribute("data-dragging");

    await drag(titleBarCenter(), { x: -100_000, y: -100_000 });

    const moved = dialog.getBoundingClientRect();

    assert.strictEqual(Math.round(moved.left), 0, "stops at the left edge");
    assert.strictEqual(Math.round(moved.top), 0, "stops at the top edge");

    await drag(titleBarCenter(), { x: 100_000, y: 100_000 });

    const end = dialog.getBoundingClientRect();

    assert.strictEqual(
      Math.round(end.right),
      document.documentElement.clientWidth,
      "stops at the right edge",
    );
    assert.strictEqual(
      Math.round(end.bottom),
      document.documentElement.clientHeight,
      "stops at the bottom edge",
    );

    await closeOf(dialog, () => click(".nvp__dialog__close"));
    await click("#trigger");

    const reopened = dialog.getBoundingClientRect();

    assert.strictEqual(dialog.style.translate, "", "a new open starts centered");
    assert.strictEqual(reopened.left, before.left);
    assert.strictEqual(reopened.top, before.top);
  });

  test("a press on the close button does not start a drag", async function (assert) {
    await render(
      <template>
        <Dialog @open={{true}} as |d|>
          <d.Dialog @title="Share">Body</d.Dialog>
        </Dialog>
      </template>,
    );

    const close = element(".nvp__dialog__close").getBoundingClientRect();
    const pointer = { pointerId: 1, button: 0, isPrimary: true };

    await triggerEvent(".nvp__dialog__close", "pointerdown", {
      ...pointer,
      clientX: close.left,
      clientY: close.top,
    });
    await triggerEvent(".nvp__dialog__title-bar", "pointermove", {
      ...pointer,
      clientX: close.left - 50,
      clientY: close.top + 50,
    });

    assert.dom("dialog").doesNotHaveAttribute("data-dragging");
    assert.strictEqual(dialogElement().style.translate, "");
  });

  test("@draggable={{false}} keeps it in the center", async function (assert) {
    await render(
      <template>
        <Dialog @open={{true}} as |d|>
          <d.Dialog @title="Share" @draggable={{false}}>Body</d.Dialog>
        </Dialog>
      </template>,
    );

    assert.dom("dialog").doesNotHaveAttribute("data-draggable");

    await drag(titleBarCenter(), { x: 20, y: 10 });

    assert.strictEqual(dialogElement().style.translate, "");
  });
});
