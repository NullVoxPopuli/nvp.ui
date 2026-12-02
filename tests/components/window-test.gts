import { fn } from "@ember/helper";
import { trackedArray } from "@ember/reactive/collections";
import { click, focus, render, rerender, triggerEvent, triggerKeyEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button, Window } from "#src/index.ts";

function windowNamed(title: string) {
  const found = Array.from(document.querySelectorAll("dialog.nvp__window")).find(
    (element) => element.querySelector("h2")?.textContent === title,
  );

  if (!(found instanceof HTMLDialogElement)) throw new Error(`No window named ${title}`);

  return found;
}

/**
 * The windows render at the end of `<body>`, outside the test root.
 */
function body(selector: string) {
  const found = document.body.querySelector(selector);

  if (!found) throw new Error(`Nothing matches ${selector}`);

  return found;
}

const layerOf = (element: HTMLElement) => Number(getComputedStyle(element).zIndex);

module("Window", function (hooks) {
  setupRenderingTest(hooks);

  test("a window is a non-modal dialog, named by its title", async function (assert) {
    await render(
      <template>
        <Window @title="Notes">Body</Window>
      </template>,
    );

    const element = windowNamed("Notes");

    assert.true(element.open);
    assert.false(element.matches(":modal"), "the page behind stays usable");
    assert.dom(element).hasAttribute("aria-labelledby", element.querySelector("h2")?.id ?? "");
    assert.dom(".nvp__window__body", document.body).hasText("Body");
    assert
      .dom(".nvp__window button", document.body)
      .doesNotExist("no close button without @onClose");
    assert.dom(".nvp__window__footer", document.body).doesNotExist();
  });

  test("many windows are open, and the newest is in front", async function (assert) {
    const titles = trackedArray(["One", "Two"]);

    await render(
      <template>
        {{#each titles as |title|}}
          <Window @title={{title}}>{{title}}</Window>
        {{/each}}
      </template>,
    );

    assert.dom("dialog[open]", document.body).exists({ count: 2 });
    assert.true(layerOf(windowNamed("Two")) > layerOf(windowNamed("One")));
    assert.dom(windowNamed("Two")).hasAttribute("data-active");
    assert.dom(windowNamed("One")).doesNotHaveAttribute("data-active");

    titles.push("Three");
    await rerender();

    assert.true(layerOf(windowNamed("Three")) > layerOf(windowNamed("Two")));
  });

  test("the focus or a press brings a window to the front", async function (assert) {
    await render(
      <template>
        <Window @title="One"><input aria-label="one" /></Window>
        <Window @title="Two"><input aria-label="two" /></Window>
      </template>,
    );

    assert.dom("[aria-label=two]", document.body).isFocused("the newest window has the focus");

    await focus(body("[aria-label=one]"));

    assert.true(layerOf(windowNamed("One")) > layerOf(windowNamed("Two")));
    assert.dom(windowNamed("One")).hasAttribute("data-active");

    const titleOfTwo = windowNamed("Two").querySelector(".nvp__window__title-bar");

    if (!titleOfTwo) throw new Error("No title bar");

    await triggerEvent(titleOfTwo, "pointerdown", { pointerId: 1, button: 0 });
    await triggerEvent(titleOfTwo, "pointerup", { pointerId: 1, button: 0 });

    assert.true(layerOf(windowNamed("Two")) > layerOf(windowNamed("One")));
    assert.dom(windowNamed("Two")).hasAttribute("data-active");
    assert.dom("[aria-label=two]", document.body).isFocused("the focus follows the press");
  });

  test("the focus moves in on open, and back on close", async function (assert) {
    const windows = trackedArray<string>([]);
    const open = () => windows.push("Notes");
    const close = (title: string) => {
      assert.step(`close ${title}`);
      windows.splice(windows.indexOf(title), 1);
    };

    await render(
      <template>
        <Button @onClick={{open}} data-test-open>Open</Button>

        {{#each windows as |title|}}
          <Window @title={{title}} @onClose={{fn close title}}>
            <input aria-label="text" />
          </Window>
        {{/each}}
      </template>,
    );

    await click("[data-test-open]");

    assert.true(
      windowNamed("Notes").contains(document.activeElement),
      "the focus is in the window",
    );

    await click(body(".nvp__window__close"));

    assert.verifySteps(["close Notes"]);
    assert.dom("dialog", document.body).doesNotExist();
    assert.dom("[data-test-open]").isFocused();
  });

  test("Escape in the window calls @onClose", async function (assert) {
    const close = () => assert.step("close");

    await render(
      <template>
        <Window @title="Notes" @onClose={{close}}><input aria-label="text" /></Window>
      </template>,
    );

    await triggerKeyEvent(body("[aria-label=text]"), "keydown", "Escape");

    assert.verifySteps(["close"]);
    assert.dom(".nvp__window__close", document.body).hasAttribute("aria-label", "Close");
  });

  test("a drag on the title bar moves the window", async function (assert) {
    await render(
      <template>
        <Window @title="Notes">Body</Window>
      </template>,
    );

    const element = windowNamed("Notes");
    const before = element.getBoundingClientRect();
    const pointer = { pointerId: 1, button: 0, isPrimary: true };
    const x = before.left + 40;
    const y = before.top + 10;

    await triggerEvent(body(".nvp__window__title-bar"), "pointerdown", {
      ...pointer,
      clientX: x,
      clientY: y,
    });
    await triggerEvent(body(".nvp__window__title-bar"), "pointermove", {
      ...pointer,
      clientX: x - 20,
      clientY: y - 10,
    });
    await triggerEvent(body(".nvp__window__title-bar"), "pointerup", {
      ...pointer,
      clientX: x - 20,
      clientY: y - 10,
    });

    assert.strictEqual(element.style.translate, "-20px -10px");
    assert.dom(element).doesNotHaveAttribute("data-dragging");
  });

  test("the footer block", async function (assert) {
    await render(
      <template>
        <Window @title="Colors">
          <:default>Body</:default>
          <:footer><Button>Done</Button></:footer>
        </Window>
      </template>,
    );

    assert.dom(".nvp__window__footer", document.body).hasText("Done");
  });
});
