import { trackedArray } from "@ember/reactive/collections";
import { click, focus, render, rerender, triggerEvent, triggerKeyEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button, Dialog, FloatingWindow, Menu } from "#src/index.ts";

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

module("FloatingWindow", function (hooks) {
  setupRenderingTest(hooks);

  test("a window is a non-modal dialog, named by its title", async function (assert) {
    await render(
      <template>
        <FloatingWindow @title="Notes">Body</FloatingWindow>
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
          <FloatingWindow @title={{title}}>{{title}}</FloatingWindow>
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
        <FloatingWindow @title="One"><input aria-label="one" /></FloatingWindow>
        <FloatingWindow @title="Two"><input aria-label="two" /></FloatingWindow>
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
          <FloatingWindow @title={{title}} @onClose={{fn close title}}>
            <input aria-label="text" />
          </FloatingWindow>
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
        <FloatingWindow @title="Notes" @onClose={{close}}><input
            aria-label="text"
          /></FloatingWindow>
      </template>,
    );

    await triggerKeyEvent(body("[aria-label=text]"), "keydown", "Escape");

    assert.verifySteps(["close"]);
    assert.dom(".nvp__window__close", document.body).hasAttribute("aria-label", "Close");
  });

  test("Escape in a dialog in the window does not close the window", async function (assert) {
    const close = () => assert.step("close window");

    await render(
      <template>
        <FloatingWindow @title="Notes" @onClose={{close}}>
          <Dialog @open={{true}} as |d|>
            <d.Dialog @title="Share"><input aria-label="email" /></d.Dialog>
          </Dialog>
        </FloatingWindow>
      </template>,
    );

    await triggerKeyEvent(body("[aria-label=email]"), "keydown", "Escape");

    assert.verifySteps([]);
  });

  test("Escape in a menu in the window does not close the window", async function (assert) {
    const close = () => assert.step("close window");

    await render(
      <template>
        <FloatingWindow @title="Notes" @onClose={{close}}>
          <Menu as |menu|>
            <menu.Trigger>Actions</menu.Trigger>
            <menu.Content as |Items|>
              <Items.Item>One</Items.Item>
            </menu.Content>
          </Menu>
        </FloatingWindow>
      </template>,
    );

    await click(body(".nvp__menu__trigger"));
    await triggerKeyEvent(body(".nvp__menu__item"), "keydown", "Escape");

    assert.verifySteps([]);
    assert.dom(".nvp__menu__content", document.body).doesNotExist("the menu closes");
  });

  test("an Escape that a control in the window handles does not close the window", async function (assert) {
    const close = () => assert.step("close window");
    const handle = (event: KeyboardEvent) => {
      assert.step("handled");
      event.preventDefault();
    };

    await render(
      <template>
        <FloatingWindow @title="Notes" @onClose={{close}}>
          <input aria-label="text" {{on "keydown" handle}} />
        </FloatingWindow>
      </template>,
    );

    await triggerKeyEvent(body("[aria-label=text]"), "keydown", "Escape");

    assert.verifySteps(["handled"]);
  });

  test("a drag on the title bar moves the window", async function (assert) {
    await render(
      <template>
        <FloatingWindow @title="Notes">Body</FloatingWindow>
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

  test("a drag on an edge or a corner resizes the window", async function (assert) {
    await render(
      <template>
        <FloatingWindow @title="Notes">Body</FloatingWindow>
      </template>,
    );

    const element = windowNamed("Notes");
    const pointer = { pointerId: 1, button: 0, isPrimary: true };

    async function drag(edge: string, dx: number, dy: number) {
      const handle = body(`.nvp__window__resize[data-edge="${edge}"]`);
      const box = handle.getBoundingClientRect();
      const x = box.left + box.width / 2;
      const y = box.top + box.height / 2;

      await triggerEvent(handle, "pointerdown", { ...pointer, clientX: x, clientY: y });
      assert.dom(element).hasAttribute("data-resizing");
      await triggerEvent(handle, "pointermove", { ...pointer, clientX: x + dx, clientY: y + dy });
      await triggerEvent(handle, "pointerup", { ...pointer, clientX: x + dx, clientY: y + dy });
      assert.dom(element).doesNotHaveAttribute("data-resizing");
    }

    assert.dom(".nvp__window__resize", document.body).exists({ count: 8 });

    const start = element.getBoundingClientRect();

    await drag("right", 40, 0);

    const wider = element.getBoundingClientRect();

    assert.strictEqual(wider.width, start.width + 40, "the right edge follows the pointer");
    assert.strictEqual(wider.left, start.left, "the left edge stays");
    assert.strictEqual(wider.top, start.top);
    assert.strictEqual(wider.height, start.height);

    await drag("top left", -20, -10);

    const bigger = element.getBoundingClientRect();

    assert.strictEqual(bigger.left, wider.left - 20);
    assert.strictEqual(bigger.top, wider.top - 10);
    assert.strictEqual(bigger.right, wider.right, "the right edge stays");
    assert.strictEqual(bigger.bottom, wider.bottom, "the bottom edge stays");

    await drag("bottom", -10_000, 0);
    await drag("bottom", 0, -10_000);

    assert.strictEqual(
      element.getBoundingClientRect().height,
      parseFloat(getComputedStyle(element).minHeight),
      "the window does not get smaller than its min-height",
    );
  });

  test("only one edge or corner is lit at a time", async function (assert) {
    await render(
      <template>
        <FloatingWindow @title="Notes">Body</FloatingWindow>
      </template>,
    );

    const pointer = { pointerId: 1, button: 0, isPrimary: true, pointerType: "mouse" };
    const lit = () =>
      Array.from(document.body.querySelectorAll(".nvp__window__resize[data-lit]")).map(
        (handle) => (handle as HTMLElement).dataset["edge"],
      );
    const right = body('.nvp__window__resize[data-edge="right"]');
    const top = body('.nvp__window__resize[data-edge="top"]');

    await triggerEvent(right, "pointerover", pointer);
    assert.deepEqual(lit(), ["right"], "the pointer near the right edge lights it");

    const box = right.getBoundingClientRect();
    const x = box.left + box.width / 2;
    const y = box.top + box.height / 2;

    await triggerEvent(right, "pointerdown", { ...pointer, clientX: x, clientY: y });
    await triggerEvent(right, "pointermove", { ...pointer, clientX: x + 30, clientY: y });
    await triggerEvent(right, "pointerup", { ...pointer, clientX: x + 30, clientY: y });
    assert.deepEqual(lit(), ["right"], "the right edge moved with the pointer, so it stays lit");

    await triggerEvent(top, "pointerover", pointer);
    assert.deepEqual(lit(), ["top"], "the top edge takes the highlight");

    const topBox = top.getBoundingClientRect();
    const tx = topBox.left + topBox.width / 2;
    const ty = topBox.top + topBox.height / 2;

    await triggerEvent(top, "pointerdown", { ...pointer, clientX: tx, clientY: ty });
    await triggerEvent(right, "pointerover", pointer);
    assert.deepEqual(lit(), ["top"], "a resize keeps the highlight on its own edge");

    await triggerEvent(top, "pointerup", { ...pointer, clientX: 1, clientY: 1 });
    assert.deepEqual(lit(), [], "a resize that ends away from the window lights nothing");

    await triggerEvent(right, "pointerover", pointer);
    await triggerEvent(document.body, "pointermove", pointer);
    assert.deepEqual(lit(), [], "the pointer on anything else turns the highlight off");
  });

  test("a drag after a resize starts from where the window is", async function (assert) {
    await render(
      <template>
        <FloatingWindow @title="Notes">Body</FloatingWindow>
      </template>,
    );

    const element = windowNamed("Notes");
    const pointer = { pointerId: 1, button: 0, isPrimary: true };
    const handle = body('.nvp__window__resize[data-edge="left"]');
    const box = handle.getBoundingClientRect();

    await triggerEvent(handle, "pointerdown", { ...pointer, clientX: box.left, clientY: box.top });
    await triggerEvent(handle, "pointermove", {
      ...pointer,
      clientX: box.left - 30,
      clientY: box.top,
    });
    await triggerEvent(handle, "pointerup", {
      ...pointer,
      clientX: box.left - 30,
      clientY: box.top,
    });

    const resized = element.getBoundingClientRect();
    const bar = body(".nvp__window__title-bar");
    const x = resized.left + 40;
    const y = resized.top + 10;

    await triggerEvent(bar, "pointerdown", { ...pointer, clientX: x, clientY: y });
    await triggerEvent(bar, "pointermove", { ...pointer, clientX: x + 5, clientY: y + 5 });
    await triggerEvent(bar, "pointerup", { ...pointer, clientX: x + 5, clientY: y + 5 });

    const moved = element.getBoundingClientRect();

    assert.strictEqual(moved.left, resized.left + 5);
    assert.strictEqual(moved.top, resized.top + 5);
    assert.strictEqual(moved.width, resized.width);
  });

  test("without decorations, the title names the window, and Escape closes it", async function (assert) {
    const close = () => assert.step("close");

    await render(
      <template>
        <FloatingWindow @title="Commands" @decorations={{false}} @onClose={{close}}>
          <input aria-label="text" />
        </FloatingWindow>
      </template>,
    );

    assert.dom(".nvp__window", document.body).hasAttribute("aria-label", "Commands");
    assert.dom(".nvp__window", document.body).doesNotHaveAttribute("aria-labelledby");
    assert.dom(".nvp__window__title-bar", document.body).doesNotExist();
    assert.dom(".nvp__window__close", document.body).doesNotExist();
    assert.dom("[aria-label=text]", document.body).isFocused();

    await triggerKeyEvent(body("[aria-label=text]"), "keydown", "Escape");

    assert.verifySteps(["close"]);
  });

  test("without decorations, a drag on the strip at the top moves the window", async function (assert) {
    await render(
      <template>
        <FloatingWindow @title="Commands" @decorations={{false}}>Body</FloatingWindow>
      </template>,
    );

    const element = body(".nvp__window") as HTMLElement;
    const strip = body(".nvp__window__drag-strip");
    const box = strip.getBoundingClientRect();
    const pointer = { pointerId: 1, button: 0, isPrimary: true };
    const x = box.left + box.width / 2;
    const y = box.top + box.height / 2;

    assert.dom(strip).hasAttribute("aria-hidden", "true");
    assert.strictEqual(
      document.elementFromPoint(x, y),
      strip,
      "the strip is above the body and the resize handles",
    );

    await triggerEvent(strip, "pointerdown", { ...pointer, clientX: x, clientY: y });
    await triggerEvent(strip, "pointermove", { ...pointer, clientX: x - 20, clientY: y - 10 });
    await triggerEvent(strip, "pointerup", { ...pointer, clientX: x - 20, clientY: y - 10 });

    assert.strictEqual(element.style.translate, "-20px -10px");
  });

  test("the footer block", async function (assert) {
    await render(
      <template>
        <FloatingWindow @title="Colors">
          <:default>Body</:default>
          <:footer><Button>Done</Button></:footer>
        </FloatingWindow>
      </template>,
    );

    assert.dom(".nvp__window__footer", document.body).hasText("Done");
  });
});
