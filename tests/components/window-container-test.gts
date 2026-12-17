import { trackedArray } from "@ember/reactive/collections";
import {
  click,
  fillIn,
  find,
  findAll,
  render,
  rerender,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitFor,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Window, WindowContainer } from "#src/index.ts";

import type { WindowDirection } from "#src/index.ts";

const pointer = { pointerId: 1, button: 0, isPrimary: true };

const STORAGE_KEY = "nvp.ui/window-container-test";

interface Saved {
  orientation: string;
  sizes: number[];
  first: Saved | number;
  second: Saved | number;
}

/**
 * The sizes of a layout, rounded, so that pixel rounding does not count.
 */
function rounded(layout: Saved | number | null): unknown {
  if (layout === null || typeof layout === "number") return layout;

  return {
    ...layout,
    sizes: layout.sizes.map(Math.round),
    first: rounded(layout.first),
    second: rounded(layout.second),
  };
}

const stored = () => rounded(JSON.parse(localStorage.getItem(STORAGE_KEY) ?? "null") as Saved);

const store = (layout: unknown) => localStorage.setItem(STORAGE_KEY, JSON.stringify(layout));

function windowNamed(title: string) {
  const found = Array.from(document.querySelectorAll(".nvp__window")).find(
    (element) => element.querySelector("h2")?.textContent === title,
  );

  if (!(found instanceof HTMLElement)) throw new Error(`No window named ${title}`);

  return found;
}

/**
 * The titles in the order of the page: left to right, then top to bottom.
 */
function the<T extends Element>(element: T | null | undefined): T {
  if (!element) throw new Error("Not found");

  return element;
}

const titles = () => findAll(".nvp__window__title").map((title) => title.textContent);

/**
 * `null` is a window, and an array is a split, with its orientation first.
 */
type Shape = null | ["horizontal" | "vertical", Shape, Shape];

function shapeOf(element: Element): Shape {
  const split = element.querySelector(":scope > .nvp__window-container__split");

  if (!split) return null;

  const [first, second] = Array.from(
    split.querySelectorAll(".nvp__window-container__panel"),
  ).filter((panel) => panel.parentElement?.closest(".nvp__window-container__split") === split);

  if (!first || !second) throw new Error("A split has two panels");

  return [
    split.getAttribute("data-orientation") as "horizontal" | "vertical",
    shapeOf(first),
    shapeOf(second),
  ];
}

const shape = () => shapeOf(the(find(".nvp__window-container")));

/**
 * Drags the title bar of a window to a point in another window.
 * `x` and `y` are parts of the width and the height of that window.
 */
async function dragTo(title: string, onto: string, x: number, y: number) {
  const bar = the(windowNamed(title).querySelector(".nvp__window__title-bar"));
  const from = bar.getBoundingClientRect();
  const to = windowNamed(onto).getBoundingClientRect();
  const start = { clientX: from.left + 20, clientY: from.top + 5 };
  const end = { clientX: to.left + to.width * x, clientY: to.top + to.height * y };

  await triggerEvent(bar, "pointerdown", { ...pointer, ...start });
  await triggerEvent(bar, "pointermove", { ...pointer, ...end });
  await triggerEvent(bar, "pointerup", { ...pointer, ...end });
}

module("WindowContainer", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(() => localStorage.removeItem(STORAGE_KEY));
  hooks.afterEach(() => localStorage.removeItem(STORAGE_KEY));

  test("windows in a container fill tiles, and do not float", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.dom(".nvp__window-container section[data-tiled]").exists({ count: 2 });
    assert.dom(".nvp__window-container dialog").doesNotExist("a tile is a region of the page");
    assert.dom(".nvp__window__resize").doesNotExist("the handles between the tiles resize");
    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.deepEqual(titles(), ["One", "Two"]);
    assert
      .dom(".nvp__window-container__handle")
      .hasAttribute("role", "separator")
      .hasAttribute("aria-label", "Resize windows");

    const one = windowNamed("One").getBoundingClientRect();
    const two = windowNamed("Two").getBoundingClientRect();

    assert.strictEqual(one.top, two.top, "side by side");
    assert.true(one.right < two.left);
    assert.strictEqual(Math.round(one.width), Math.round(two.width), "half each");
  });

  test("the windows of the first render do not take the focus, and a window that opens later does", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}}><input aria-label={{note}} /></Window>
        </WindowContainer>
      </template>,
    );

    assert.dom("[aria-label=One]").isNotFocused();
    assert.dom("[aria-label=Two]").isNotFocused();
    assert
      .dom(".nvp__window-container section[aria-labelledby]")
      .exists({ count: 2 }, "each tile is a named region");

    notes.push("Three");
    await rerender();

    assert.dom("[aria-label=Three]").isFocused();
  });

  test("a new window splits the window with the focus, along its longer side", async function (assert) {
    const notes = trackedArray(["One"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 400px" as |note|>
          <Window @title={{note}}><input aria-label={{note}} /></Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(shape(), null);

    notes.push("Two");
    await rerender();

    assert.deepEqual(shape(), ["horizontal", null, null], "a wide tile splits left and right");
    assert.dom("[aria-label=Two]").isFocused("the new window has the focus");

    notes.push("Three");
    await rerender();

    assert.deepEqual(
      shape(),
      ["horizontal", null, ["vertical", null, null]],
      "the tall tile of Two splits top and bottom",
    );

    await click("[aria-label=One]");
    notes.push("Four");
    await rerender();

    assert.deepEqual(shape(), ["horizontal", ["vertical", null, null], ["vertical", null, null]]);
    assert.deepEqual(titles(), ["One", "Four", "Two", "Three"]);
  });

  test("a new window asks for its @size, and the other half takes the rest", async function (assert) {
    const notes = trackedArray(["Editor"]);
    const sizes: Record<string, number> = { Files: 30, Wide: 95 };
    const sizeOf = (note: string) => sizes[note];

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note|
        >
          <Window @title={{note}} @size={{sizeOf note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    notes.push("Files");
    await rerender();

    assert.deepEqual(stored(), { orientation: "horizontal", sizes: [70, 30], first: 0, second: 1 });

    const editor = windowNamed("Editor").getBoundingClientRect();
    const files = windowNamed("Files").getBoundingClientRect();

    assert.true(editor.width > files.width * 2, "Files takes 30% of the split");

    notes.splice(1, 1);
    await rerender();
    notes.push("Files");
    await rerender();

    assert.deepEqual(
      stored(),
      { orientation: "horizontal", sizes: [70, 30], first: 0, second: 1 },
      "a window that comes back asks again",
    );

    notes.splice(1, 1);
    notes.push("Wide");
    await rerender();

    assert.deepEqual(
      stored(),
      { orientation: "horizontal", sizes: [10, 90], first: 0, second: 1 },
      "a size that leaves no room for the other half is cut",
    );
  });

  test("the windows of the first render ask for their @size too", async function (assert) {
    const notes = trackedArray(["Editor", "Files"]);
    const sizeOf = (note: string) => (note === "Files" ? 25 : undefined);

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note|
        >
          <Window @title={{note}} @size={{sizeOf note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(stored(), { orientation: "horizontal", sizes: [75, 25], first: 0, second: 1 });
  });

  test("a moved window asks for its @size in its new split", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);
    const sizeOf = (note: string) => (note === "Three" ? 20 : undefined);

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note|
        >
          <Window @title={{note}} @size={{sizeOf note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    await dragTo("Three", "One", 0.1, 0.5);

    assert.deepEqual(stored(), {
      orientation: "horizontal",
      sizes: [50, 50],
      first: { orientation: "horizontal", sizes: [20, 80], first: 2, second: 0 },
      second: 1,
    });
  });

  test("the other half of a split takes the space of a closed window", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);
    const close = (note: string) => notes.splice(notes.indexOf(note), 1);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}} @onClose={{fn close note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(shape(), ["horizontal", null, ["vertical", null, null]]);

    await click(the(windowNamed("Two").querySelector(".nvp__window__close")));

    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.deepEqual(titles(), ["One", "Three"]);

    await click(the(windowNamed("One").querySelector(".nvp__window__close")));

    assert.deepEqual(shape(), null);
    assert.dom(".nvp__window-container__handle").doesNotExist();
  });

  test("a drag on the title bar moves the window to the nearest side of another tile", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}}><input aria-label={{note}} /></Window>
        </WindowContainer>
      </template>,
    );

    await fillIn("[aria-label=Three]", "kept");

    await dragTo("Three", "One", 0.1, 0.5);

    assert.deepEqual(shape(), ["horizontal", ["horizontal", null, null], null]);
    assert.deepEqual(titles(), ["Three", "One", "Two"], "Three is on the left of One");
    assert.dom("[aria-label=Three]").hasValue("kept", "the window moved, it did not render again");
    assert.dom(".nvp__window-container__drop").isNotVisible();

    await dragTo("Two", "One", 0.5, 0.9);

    assert.deepEqual(shape(), ["horizontal", null, ["vertical", null, null]]);
    assert.deepEqual(titles(), ["Three", "One", "Two"], "Two is below One");
  });

  test("a drag on the strip of a window without decorations moves it to another tile", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}} @decorations={{false}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    const panels = () => findAll(".nvp__window").map((window) => window.getAttribute("aria-label"));

    assert.deepEqual(panels(), ["One", "Two"]);

    const two = the(find("[aria-label=Two]"));
    const strip = the(two.querySelector(".nvp__window__drag-strip"));
    const from = strip.getBoundingClientRect();
    const to = the(find("[aria-label=One]")).getBoundingClientRect();
    const start = { clientX: from.left + 20, clientY: from.top + 5 };
    const end = { clientX: to.left + to.width * 0.1, clientY: to.top + to.height * 0.5 };

    await triggerEvent(strip, "pointerdown", { ...pointer, ...start });
    await triggerEvent(strip, "pointermove", { ...pointer, ...end });
    await triggerEvent(strip, "pointerup", { ...pointer, ...end });

    assert.deepEqual(panels(), ["Two", "One"], "Two is on the left of One");
  });

  test("tile.move() takes a window past the next tile in a direction", async function (assert) {
    const notes = trackedArray(["One", "Two"]);
    const directions: WindowDirection[] = ["left", "right", "up", "down"];

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 900px; height: 300px" as |note tile|>
          <Window @title={{note}}>
            <input aria-label={{note}} />
            {{#each directions as |direction|}}
              <button
                type="button"
                aria-label="{{note}} {{direction}}"
                {{on "click" (fn tile.move direction)}}
              >
                {{direction}}
              </button>
            {{/each}}
          </Window>
        </WindowContainer>
      </template>,
    );

    notes.push("Three");
    await rerender();

    assert.deepEqual(shape(), ["horizontal", null, ["horizontal", null, null]]);

    await fillIn("[aria-label=One]", "kept");
    await click("[aria-label='One right']");

    assert.deepEqual(titles(), ["Two", "One", "Three"], "One trades places with Two");
    assert.dom("[aria-label=One]").hasValue("kept", "the window moved, it did not render again");
    assert.dom("[aria-label='One right']").isFocused("the focus stays in the moved window");

    await click("[aria-label='One right']");

    assert.deepEqual(titles(), ["Two", "Three", "One"]);

    await click("[aria-label='One right']");

    assert.deepEqual(titles(), ["Two", "Three", "One"], "at the edge, nothing moves");
    assert.deepEqual(shape(), ["horizontal", null, ["horizontal", null, null]]);

    await click("[aria-label='Three down']");

    assert.deepEqual(
      shape(),
      ["vertical", ["horizontal", null, null], null],
      "with no tile below, Three takes the full width at the bottom",
    );
    assert.deepEqual(titles(), ["Two", "One", "Three"]);

    await click("[aria-label='Two down']");

    assert.deepEqual(
      shape(),
      ["vertical", null, ["vertical", null, null]],
      "Two goes past Three, and One takes the top",
    );
    assert.deepEqual(titles(), ["One", "Three", "Two"]);
  });

  test("tile.focus() moves the focus to the window of the next tile", async function (assert) {
    const notes = trackedArray(["One", "Two"]);
    const close = () => {};

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note tile|>
          <Window @title={{note}} @onClose={{close}}>
            <button type="button" aria-label="{{note}} left" {{on "click" (fn tile.focus "left")}}>
              left
            </button>
            <button
              type="button"
              aria-label="{{note}} right"
              {{on "click" (fn tile.focus "right")}}
            >
              right
            </button>
            <input aria-label={{note}} />
          </Window>
        </WindowContainer>
      </template>,
    );

    await click("[aria-label='One right']");

    assert
      .dom("[aria-label='Two left']")
      .isFocused("the first field in the body, not the close button");

    await click("[aria-label=Two]");
    await click("[aria-label=One]");
    await click("[aria-label='One right']");

    assert.dom("[aria-label=Two]").isFocused("where the focus in Two was the last time");

    await click("[aria-label='One left']");

    assert.dom("[aria-label='One left']").isFocused("with no tile there, the focus stays");
  });

  test("tile.rotate() turns the split of the window a quarter turn clockwise", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note tile|
        >
          <Window @title={{note}}>
            <button type="button" aria-label="Rotate {{note}}" {{on "click" tile.rotate}}>
              rotate
            </button>
          </Window>
        </WindowContainer>
      </template>,
    );

    await click("[aria-label='Rotate One']");

    assert.deepEqual(shape(), ["vertical", null, null]);
    assert.deepEqual(titles(), ["One", "Two"], "One is above Two");
    assert.dom("[aria-label='Rotate One']").isFocused("the focus stays in the window");

    await click("[aria-label='Rotate One']");

    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.deepEqual(titles(), ["Two", "One"], "Two is on the left of One");

    await click("[aria-label='Rotate One']");
    await click("[aria-label='Rotate One']");

    assert.deepEqual(titles(), ["One", "Two"], "four turns are the first layout");
    assert.deepEqual(stored(), { orientation: "horizontal", sizes: [50, 50], first: 0, second: 1 });
  });

  test("a moved window flies from its old tile to its new one", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    const bar = the(windowNamed("Two").querySelector(".nvp__window__title-bar"));
    const from = bar.getBoundingClientRect();
    const to = windowNamed("One").getBoundingClientRect();
    const start = { clientX: from.left + 20, clientY: from.top + 5 };
    const end = { clientX: to.left + to.width * 0.1, clientY: to.top + to.height * 0.5 };

    await triggerEvent(bar, "pointerdown", { ...pointer, ...start });
    await triggerEvent(bar, "pointermove", { ...pointer, ...end });

    const released = triggerEvent(bar, "pointerup", { ...pointer, ...end });

    await waitFor(".nvp__window-container[data-moving] .nvp__window-container__slot[data-moving]");

    const flying = windowNamed("Two").getBoundingClientRect();

    await released;

    const landed = windowNamed("Two").getBoundingClientRect();

    assert.deepEqual(titles(), ["Two", "One"]);
    assert.true(flying.left > landed.left + 1, "Two starts from its old tile, on the right");
    assert.dom(".nvp__window-container").doesNotHaveAttribute("data-moving", "the move ended");
  });

  test("a window that changes size does not stretch its content", async function (assert) {
    const notes = trackedArray(["Editor"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    const body = the(windowNamed("Editor").querySelector<HTMLElement>(".nvp__window__body"));
    const frame = the(body.closest<HTMLElement>(".nvp__window"));

    notes.push("Files");

    const moved = settled();

    await waitFor(".nvp__window-container[data-moving]");

    const slot = the(body.closest<HTMLElement>(".nvp__window-container__slot"));
    const { a, d } = new DOMMatrix(getComputedStyle(slot).transform);

    assert.deepEqual([a, d], [1, 1], "the window is not scaled");
    assert.true(
      Math.abs(body.getBoundingClientRect().right - frame.getBoundingClientRect().right) <= 1,
      "the body, and its scrollbar, stay inside the window",
    );

    await moved;

    assert.strictEqual(body.getAttribute("style"), null, "the body has no held size");
  });

  test("the drop preview shows the half that the window takes", async function (assert) {
    const notes = trackedArray(["One", "Two"]);
    const close = (note: string) => assert.step(`close ${note}`);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}} @onClose={{fn close note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    const bar = the(windowNamed("Two").querySelector(".nvp__window__title-bar"));
    const from = bar.getBoundingClientRect();
    const tile = the(find(".nvp__window-container__slot")).getBoundingClientRect();

    await triggerEvent(bar, "pointerdown", {
      ...pointer,
      clientX: from.left + 20,
      clientY: from.top + 5,
    });
    await triggerEvent(bar, "pointermove", {
      ...pointer,
      clientX: tile.left + tile.width / 2,
      clientY: tile.top + tile.height * 0.1,
    });

    const drop = the(find(".nvp__window-container__drop"));
    const box = drop.getBoundingClientRect();

    assert.dom(drop).isVisible().hasAttribute("data-zone", "top");
    assert.dom(windowNamed("Two")).hasAttribute("data-dragging");
    assert.strictEqual(Math.round(box.top), Math.round(tile.top));
    assert.strictEqual(Math.round(box.height), Math.round(tile.height / 2));

    await triggerKeyEvent(windowNamed("Two"), "keydown", "Escape");

    assert.dom(drop).isNotVisible("Escape stops the drag");
    assert.dom(windowNamed("Two")).doesNotHaveAttribute("data-dragging");
    assert.verifySteps([], "and does not close the window");

    await triggerEvent(bar, "pointerup", { ...pointer, clientX: tile.left, clientY: tile.top });

    assert.deepEqual(titles(), ["One", "Two"], "the windows stay where they were");
  });

  test("the focus stays in a window that moves", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}}><input aria-label={{note}} /></Window>
        </WindowContainer>
      </template>,
    );

    await click("[aria-label=Two]");
    await dragTo("Two", "One", 0.5, 0.1);

    assert.deepEqual(shape(), ["vertical", null, null]);
    assert.dom("[aria-label=Two]").isFocused();
  });

  test("a window inside a tiled window floats", async function (assert) {
    const notes = trackedArray(["One"]);

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 300px" as |note|>
          <Window @title={{note}}>
            <Window @title="Inner">Inner</Window>
          </Window>
        </WindowContainer>
      </template>,
    );

    assert.dom(windowNamed("One")).hasAttribute("data-tiled");
    assert.dom(windowNamed("Inner")).doesNotHaveAttribute("data-tiled");
    assert.strictEqual(windowNamed("Inner").parentElement, document.body);
  });

  test("the layout is saved after each change, and a new container starts from it", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(stored(), { orientation: "horizontal", sizes: [50, 50], first: 0, second: 1 });

    notes.push("Three");
    await rerender();

    await triggerKeyEvent(".nvp__window-container__handle", "keydown", "ArrowRight", {
      shiftKey: true,
    });

    const layout = {
      orientation: "horizontal",
      sizes: [60, 40],
      first: 0,
      second: { orientation: "vertical", sizes: [50, 50], first: 1, second: 2 },
    };

    assert.deepEqual(stored(), layout, "a resize changes the sizes");

    const reloaded = trackedArray(["One", "Two", "Three"]);

    await render(
      <template>
        <WindowContainer
          @windows={{reloaded}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(shape(), ["horizontal", null, ["vertical", null, null]]);
    assert.deepEqual(titles(), ["One", "Two", "Three"]);
    assert.deepEqual(stored(), layout, "the sizes came back");

    const one = windowNamed("One").getBoundingClientRect();
    const two = windowNamed("Two").getBoundingClientRect();

    assert.true(one.width > two.width * 1.3, "One is wider than Two, as it was");

    reloaded.splice(0, 1);
    await rerender();

    assert.deepEqual(
      stored(),
      { orientation: "vertical", sizes: [50, 50], first: 0, second: 1 },
      "the indexes follow the list",
    );

    reloaded.splice(0, 2);
    await rerender();

    assert.strictEqual(localStorage.getItem(STORAGE_KEY), null, "no windows, no layout");
  });

  test("a layout keeps only the windows that are there", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    store({
      orientation: "vertical",
      sizes: [30, 70],
      first: 5,
      second: { orientation: "horizontal", sizes: [50, 50], first: 0, second: 1 },
    });

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(
      shape(),
      ["horizontal", null, ["vertical", null, null]],
      "index 5 is gone, its split too, and Three split the last tile",
    );
    assert.deepEqual(titles(), ["One", "Two", "Three"]);
  });

  test("a layout that is not a layout is no layout", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    store({ orientation: "diagonal" });

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(shape(), ["horizontal", null, null]);
  });

  test("@defaultLayout is the first layout when nothing is saved", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);
    const defaultLayout = {
      orientation: "vertical",
      sizes: [25, 75],
      first: 0,
      second: { orientation: "horizontal", sizes: [50, 50], first: 1, second: 2 },
    } as const;

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          @defaultLayout={{defaultLayout}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(shape(), ["vertical", null, ["horizontal", null, null]]);
    assert.deepEqual(titles(), ["One", "Two", "Three"]);

    /**
     * `#ember-testing` is scaled, so compare parts of the container, not pixels.
     */
    const container = the(find(".nvp__window-container")).getBoundingClientRect().height;
    const one = windowNamed("One").getBoundingClientRect().height;

    assert.strictEqual(Math.round((one / container) * 10), 2, "One has about 25% of the height");
  });

  test("a saved layout wins over @defaultLayout", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    store({ orientation: "horizontal", sizes: [50, 50], first: 1, second: 0 });

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @storageKey={{STORAGE_KEY}}
          @defaultLayout={{hash orientation="vertical" sizes=(array 50 50) first=0 second=1}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.true(
      windowNamed("Two").getBoundingClientRect().left <
        windowNamed("One").getBoundingClientRect().left,
      "Two is on the left, as saved",
    );
  });

  test("a window that @defaultLayout does not place splits a tile", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    await render(
      <template>
        <WindowContainer
          @windows={{notes}}
          @defaultLayout={{hash orientation="vertical" sizes=(array 50 50) first=0 second=1}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.deepEqual(titles(), ["One", "Two", "Three"]);
    assert.strictEqual(shape()?.[0], "vertical", "the default layout is there");
  });

  test("without @storageKey, nothing is saved", async function (assert) {
    const notes = trackedArray(["One", "Two"]);
    const before = localStorage.length;

    await render(
      <template>
        <WindowContainer @windows={{notes}} style="width: 600px; height: 400px" as |note|>
          <Window @title={{note}}>{{note}}</Window>
        </WindowContainer>
      </template>,
    );

    assert.strictEqual(localStorage.length, before);
  });
});
