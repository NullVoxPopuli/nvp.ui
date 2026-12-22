import { tracked } from "@glimmer/tracking";
import { trackedArray } from "@ember/reactive/collections";
import {
  click,
  fillIn,
  find,
  findAll,
  focus,
  render,
  rerender,
  settled,
  setupOnerror,
  triggerEvent,
  triggerKeyEvent,
  waitFor,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Dialog, FloatingWindow, Menu, Tile, TileTree } from "#src/index.ts";

import type { WindowDirection } from "#src/index.ts";

const pointer = { pointerId: 1, button: 0, isPrimary: true };

const STORAGE_KEY = "nvp.ui/tile-tree-test";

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

/**
 * qunit-dom counts an element with `visibility: hidden` as visible.
 */
const hidden = (element: Element) => getComputedStyle(element).visibility === "hidden";

const titles = () => findAll(".nvp__window__title").map((title) => title.textContent);

/**
 * `null` is a window, and an array is a split, with its orientation first.
 */
type Shape = null | ["horizontal" | "vertical", Shape, Shape];

function shapeOf(element: Element): Shape {
  const split = element.querySelector(":scope > .nvp__tile-tree__split");

  if (!split) return null;

  const [first, second] = Array.from(split.querySelectorAll(".nvp__tile-tree__panel")).filter(
    (panel) => panel.parentElement?.closest(".nvp__tile-tree__split") === split,
  );

  if (!first || !second) throw new Error("A split has two panels");

  return [
    split.getAttribute("data-orientation") as "horizontal" | "vertical",
    shapeOf(first),
    shapeOf(second),
  ];
}

const shape = () => shapeOf(the(find(".nvp__tile-tree")));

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

module("TileTree", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(() => localStorage.removeItem(STORAGE_KEY));
  hooks.afterEach(() => localStorage.removeItem(STORAGE_KEY));

  test("windows in a container fill tiles, and do not float", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.dom(".nvp__tile-tree section[data-tiled]").exists({ count: 2 });
    assert.dom(".nvp__tile-tree dialog").doesNotExist("a tile is a region of the page");
    assert.dom(".nvp__window__resize").doesNotExist("the handles between the tiles resize");
    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.deepEqual(titles(), ["One", "Two"]);
    assert
      .dom(".nvp__tile-tree__handle")
      .hasAttribute("role", "separator")
      .hasAttribute("aria-label", "Resize windows");

    const one = windowNamed("One").getBoundingClientRect();
    const two = windowNamed("Two").getBoundingClientRect();

    assert.strictEqual(one.top, two.top, "side by side");
    assert.true(one.right < two.left);
    assert.strictEqual(Math.round(one.width), Math.round(two.width), "half each");
  });

  test("a tile does not take the focus when it renders", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}><input aria-label={{note}} /></Tile>
        </TileTree>
      </template>,
    );

    assert.dom("[aria-label=One]").isNotFocused();
    assert.dom("[aria-label=Two]").isNotFocused();
    assert
      .dom(".nvp__tile-tree section[aria-labelledby]")
      .exists({ count: 2 }, "each tile is a named region");

    notes.push("Three");
    await rerender();

    assert.dom("[aria-label=Three]").isNotFocused("also a tile that opens later");
  });

  test("the focus stays in its tile when a new tile splits the layout", async function (assert) {
    const notes = trackedArray(["One"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}><input aria-label={{note}} /></Tile>
        </TileTree>
      </template>,
    );

    await focus("[aria-label=One]");

    notes.push("Two");
    await rerender();

    assert.dom("[aria-label=One]").isFocused();

    notes.push("Three");
    await rerender();

    assert.dom("[aria-label=One]").isFocused("also after a second new tile");
  });

  test("a new window splits the window with the focus, along its longer side", async function (assert) {
    const notes = trackedArray(["One"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 400px" as |note|>
          <Tile @title={{note}}><input aria-label={{note}} /></Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(shape(), null);

    notes.push("Two");
    await rerender();

    assert.deepEqual(shape(), ["horizontal", null, null], "a wide tile splits left and right");

    await focus("[aria-label=Two]");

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
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note|
        >
          <Tile @title={{note}} @size={{sizeOf note}}>{{note}}</Tile>
        </TileTree>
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

  test("a tile keeps its @minHeight, in its split and in the splits around it", async function (assert) {
    const notes = trackedArray(["Player", "Queue", "Notes"]);
    const minHeightOf = (note: string) => (note === "Player" ? ("200px" as const) : undefined);
    const defaultLayout = {
      orientation: "vertical",
      sizes: [50, 50],
      first: { orientation: "vertical", sizes: [50, 50], first: 0, second: 1 },
      second: 2,
    } as const;

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @defaultLayout={{defaultLayout}}
          style="width: 400px; height: 600px"
          as |note|
        >
          <Tile @title={{note}} @minHeight={{minHeightOf note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    /**
     * `offsetHeight` is in CSS pixels, which the scale of `#ember-testing` does not change.
     */
    const player = () => the(windowNamed("Player").closest<HTMLElement>(".nvp__tile-tree__panel"));
    const outerSplit = the(find(".nvp__tile-tree > .nvp__tile-tree__split"));
    const outer = the(
      findAll(".nvp__tile-tree__handle").find(
        (handle) => handle.closest(".nvp__tile-tree__split") === outerSplit,
      ),
    );

    assert.true(player().offsetHeight >= 200, "Player starts at 200px or more");

    await triggerKeyEvent(outer, "keydown", "Home");

    assert.strictEqual(
      player().offsetHeight,
      200,
      "the outer handle stops at the minimum of Player",
    );

    the(document.querySelector<HTMLElement>(".nvp__tile-tree")).style.height = "300px";

    assert.strictEqual(player().offsetHeight, 200, "Player keeps 200px in a smaller container");
  });

  test("the container keeps the @minHeight of a tile that fills it", async function (assert) {
    const notes = trackedArray(["Player", "Queue"]);
    const minHeightOf = (note: string) => (note === "Player" ? ("200px" as const) : undefined);
    const defaultLayout = {
      orientation: "horizontal",
      sizes: [50, 50],
      first: 0,
      second: 1,
    } as const;

    await render(
      <template>
        <div style="display: flex; flex-direction: column; height: 100px">
          <TileTree
            @tiles={{notes}}
            @defaultLayout={{defaultLayout}}
            style="width: 400px; flex: 1; min-height: 0"
            as |note|
          >
            <Tile @title={{note}} @minHeight={{minHeightOf note}}>{{note}}</Tile>
          </TileTree>
        </div>
      </template>,
    );

    const player = the(windowNamed("Player").closest<HTMLElement>(".nvp__tile-tree__panel"));

    assert.strictEqual(player.offsetHeight, 200, "the container grows past its 100px parent");

    notes.splice(0, 1);
    await rerender();

    assert.true(
      the(document.querySelector<HTMLElement>(".nvp__tile-tree")).offsetHeight < 200,
      "without Player, the container fits its parent again",
    );
  });

  test("a tile that changes its @minHeight changes the minimum of the container", async function (assert) {
    const notes = trackedArray(["Player", "Queue"]);
    const minHeight = tracked<`${number}px` | undefined>(undefined);
    const minHeightOf = (note: string) => (note === "Player" ? minHeight.value : undefined);

    await render(
      <template>
        <div style="display: flex; flex-direction: column; height: 100px">
          <TileTree @tiles={{notes}} style="width: 400px; flex: 1; min-height: 0" as |note|>
            <Tile @title={{note}} @minHeight={{minHeightOf note}}>{{note}}</Tile>
          </TileTree>
        </div>
      </template>,
    );

    const container = the(document.querySelector<HTMLElement>(".nvp__tile-tree"));

    assert.true(container.offsetHeight <= 100, "no minimum, and the container fits its parent");

    minHeight.value = "200px";
    await rerender();

    assert.true(container.offsetHeight >= 200, "the container grows to the new minimum");

    minHeight.value = undefined;
    await rerender();

    assert.true(container.offsetHeight <= 100, "and fits its parent again without it");
  });

  test("the windows of the first render ask for their @size too", async function (assert) {
    const notes = trackedArray(["Editor", "Files"]);
    const sizeOf = (note: string) => (note === "Files" ? 25 : undefined);

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note|
        >
          <Tile @title={{note}} @size={{sizeOf note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(stored(), { orientation: "horizontal", sizes: [75, 25], first: 0, second: 1 });
  });

  test("a moved window asks for its @size in its new split", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);
    const sizeOf = (note: string) => (note === "Three" ? 20 : undefined);

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note|
        >
          <Tile @title={{note}} @size={{sizeOf note}}>{{note}}</Tile>
        </TileTree>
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

  test("Escape in a tile closes it, but not Escape in a dialog or menu in the tile", async function (assert) {
    const close = () => assert.step("close tile");

    await render(
      <template>
        <Tile @title="Notes" @onClose={{close}}>
          <input aria-label="text" />

          <Dialog @open={{true}} as |d|>
            <d.Dialog @title="Share"><input aria-label="email" /></d.Dialog>
          </Dialog>

          <Menu as |menu|>
            <menu.Trigger>Actions</menu.Trigger>
            <menu.Content as |Items|>
              <Items.Item>One</Items.Item>
            </menu.Content>
          </Menu>
        </Tile>
      </template>,
    );

    await triggerKeyEvent("[aria-label=email]", "keydown", "Escape");
    assert.verifySteps([], "a dialog in the tile");

    await click(".nvp__menu__trigger");
    await triggerKeyEvent(".nvp__menu__item", "keydown", "Escape");
    assert.verifySteps([], "a menu in the tile");
    assert.dom(".nvp__menu__content").doesNotExist("the menu closes");

    await triggerKeyEvent("[aria-label=text]", "keydown", "Escape");
    assert.verifySteps(["close tile"]);
  });

  test("the other half of a split takes the space of a closed window", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);
    const close = (note: string) => notes.splice(notes.indexOf(note), 1);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}} @onClose={{fn close note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(shape(), ["horizontal", null, ["vertical", null, null]]);

    await click(the(windowNamed("Two").querySelector(".nvp__window__close")));

    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.deepEqual(titles(), ["One", "Three"]);

    await click(the(windowNamed("One").querySelector(".nvp__window__close")));

    assert.deepEqual(shape(), null);
    assert.dom(".nvp__tile-tree__handle").doesNotExist();
  });

  test("a drag on the title bar moves the window to the nearest side of another tile", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}><input aria-label={{note}} /></Tile>
        </TileTree>
      </template>,
    );

    await fillIn("[aria-label=Three]", "kept");

    await dragTo("Three", "One", 0.1, 0.5);

    assert.deepEqual(shape(), ["horizontal", ["horizontal", null, null], null]);
    assert.deepEqual(titles(), ["Three", "One", "Two"], "Three is on the left of One");
    assert.dom("[aria-label=Three]").hasValue("kept", "the window moved, it did not render again");
    assert.dom(".nvp__tile-tree__drop").isNotVisible();

    await dragTo("Two", "One", 0.5, 0.9);

    assert.deepEqual(shape(), ["horizontal", null, ["vertical", null, null]]);
    assert.deepEqual(titles(), ["Three", "One", "Two"], "Two is below One");
  });

  test("a drag on the strip of a window without decorations moves it to another tile", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}} @decorations={{false}}>{{note}}</Tile>
        </TileTree>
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
        <TileTree @tiles={{notes}} style="width: 900px; height: 300px" as |note tile|>
          <Tile @title={{note}}>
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
          </Tile>
        </TileTree>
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
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note tile|>
          <Tile @title={{note}} @onClose={{close}}>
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
          </Tile>
        </TileTree>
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
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note tile|
        >
          <Tile @title={{note}}>
            <button type="button" aria-label="Rotate {{note}}" {{on "click" tile.rotate}}>
              rotate
            </button>
          </Tile>
        </TileTree>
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
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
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

    await waitFor(".nvp__tile-tree[data-moving] .nvp__tile-tree__slot[data-moving]");

    const flying = windowNamed("Two").getBoundingClientRect();

    await released;

    const landed = windowNamed("Two").getBoundingClientRect();

    assert.deepEqual(titles(), ["Two", "One"]);
    assert.true(flying.left > landed.left + 1, "Two starts from its old tile, on the right");
    assert.dom(".nvp__tile-tree").doesNotHaveAttribute("data-moving", "the move ended");
  });

  test("a window that changes size does not stretch its content", async function (assert) {
    const notes = trackedArray(["Editor"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    const body = the(windowNamed("Editor").querySelector<HTMLElement>(".nvp__window__body"));
    const frame = the(body.closest<HTMLElement>(".nvp__window"));

    notes.push("Files");

    const moved = settled();

    await waitFor(".nvp__tile-tree[data-moving]");

    const slot = the(body.closest<HTMLElement>(".nvp__tile-tree__slot"));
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
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}} @onClose={{fn close note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    const bar = the(windowNamed("Two").querySelector(".nvp__window__title-bar"));
    const from = bar.getBoundingClientRect();
    const tile = the(find(".nvp__tile-tree__slot")).getBoundingClientRect();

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

    const drop = the(find(".nvp__tile-tree__drop"));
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
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}><input aria-label={{note}} /></Tile>
        </TileTree>
      </template>,
    );

    await click("[aria-label=Two]");
    await dragTo("Two", "One", 0.5, 0.1);

    assert.deepEqual(shape(), ["vertical", null, null]);
    assert.dom("[aria-label=Two]").isFocused();
  });

  test("the maximize button covers the container with the window, and the restore button puts it back", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 300px"
          as |note|
        >
          <Tile @title={{note}}><input aria-label={{note}} /></Tile>
        </TileTree>
      </template>,
    );

    const box = (title: string) => {
      const rect = windowNamed(title).getBoundingClientRect();

      return [rect.left, rect.top, rect.width, rect.height].map(Math.round);
    };
    const maximize = () => the(windowNamed("Two").querySelector(".nvp__window__maximize"));
    const inTile = box("Two");
    const layout = stored();

    assert.dom(maximize()).hasAria("label", "Maximize");

    await click(maximize());

    const container = the(find(".nvp__tile-tree")).getBoundingClientRect();
    const covered = windowNamed("Two").getBoundingClientRect();

    assert
      .dom(maximize())
      .hasAria("label", "Restore")
      .isFocused("the same button, so the focus stays");
    assert.true(covered.width > container.width - 40, "as wide as the container, less the gaps");
    assert.true(covered.height > container.height - 40, "as tall as the container, less the gaps");
    assert.deepEqual(shape(), ["horizontal", null, ["vertical", null, null]], "the layout stays");
    assert.deepEqual(stored(), layout, "and so does the saved layout");
    assert.true(hidden(windowNamed("One")), "the other windows are hidden under it");
    assert.true(hidden(windowNamed("Three")));
    assert.true(hidden(the(find(".nvp__tile-tree__handle"))), "and so are the handles");

    await click(maximize());

    assert.dom(maximize()).hasAria("label", "Maximize").isFocused();
    assert.deepEqual(box("Two"), inTile, "back in its tile");
    assert.false(hidden(windowNamed("One")));
    assert.false(hidden(windowNamed("Three")));
  });

  test("a maximized window grows from its tile, and shrinks back to it", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    const button = the(windowNamed("Two").querySelector(".nvp__window__maximize"));
    const inTile = windowNamed("Two").getBoundingClientRect();

    let clicked = click(button);

    await waitFor(".nvp__tile-tree[data-moving] .nvp__tile-tree__slot[data-moving]");

    const growing = windowNamed("Two").getBoundingClientRect();

    await clicked;

    const covering = windowNamed("Two").getBoundingClientRect();

    assert.true(growing.left > covering.left + 1, "Two starts from its tile, on the right");
    assert.true(growing.width < covering.width - 1);
    assert.dom(".nvp__tile-tree").doesNotHaveAttribute("data-moving", "the growth ended");

    clicked = click(button);

    await waitFor(".nvp__tile-tree[data-moving] .nvp__tile-tree__slot[data-moving]");

    const shrinking = windowNamed("Two").getBoundingClientRect();

    await clicked;

    assert.true(shrinking.left < inTile.left - 1, "Two starts from the whole container");
    assert.deepEqual(
      windowNamed("Two").getBoundingClientRect().toJSON(),
      inTile.toJSON(),
      "and ends in its tile",
    );
  });

  for (const dir of ["ltr", "rtl"] as const) {
    test(`in ${dir} text, a window in each corner grows from its tile and shrinks back to it`, async function (assert) {
      const notes = trackedArray(["One", "Two", "Three", "Four"]);
      const layout = {
        orientation: "horizontal",
        sizes: [50, 50],
        first: { orientation: "vertical", sizes: [50, 50], first: 0, second: 1 },
        second: { orientation: "vertical", sizes: [50, 50], first: 2, second: 3 },
      } as const;

      await render(
        <template>
          <div dir={{dir}}>
            <TileTree
              @tiles={{notes}}
              @defaultLayout={{layout}}
              style="width: 600px; height: 300px"
              as |note|
            >
              <Tile @title={{note}}>{{note}}</Tile>
            </TileTree>
          </div>
        </template>,
      );

      const SIDES = ["left", "top", "right", "bottom"] as const;

      type Sides = Record<(typeof SIDES)[number], number>;

      const sides = ({ left, top, right, bottom }: DOMRect): Sides => ({
        left,
        top,
        right,
        bottom,
      });

      /**
       * Pauses the animation of the window halfway, where each side is between its two places.
       */
      async function halfway(title: string) {
        const clicked = click(the(windowNamed(title).querySelector(".nvp__window__maximize")));

        await waitFor(".nvp__tile-tree[data-moving] .nvp__tile-tree__slot[data-moving]");

        const slot = the(windowNamed(title).parentElement);
        const [animation] = slot.getAnimations();

        if (!animation) throw new Error("No animation");

        animation.pause();
        animation.currentTime = 100;

        const middle = sides(windowNamed(title).getBoundingClientRect());

        animation.play();
        await clicked;

        return middle;
      }

      for (const title of ["One", "Two", "Three", "Four"]) {
        const inTile = sides(windowNamed(title).getBoundingClientRect());
        const growing = await halfway(title);
        const covering = sides(windowNamed(title).getBoundingClientRect());
        const shrinking = await halfway(title);
        const back = sides(windowNamed(title).getBoundingClientRect());

        /**
         * A side that moves is strictly between its two places, and the others stay.
         */
        const between = (middle: Sides, from: Sides, to: Sides) =>
          SIDES.every((side) => {
            const low = Math.min(from[side], to[side]) - 0.5;
            const high = Math.max(from[side], to[side]) + 0.5;
            const moves = high - low > 2;
            const value = middle[side];

            return (
              value >= low && value <= high && (!moves || (value > low + 1 && value < high - 1))
            );
          });

        assert.true(between(growing, inTile, covering), `${title} grows on each side that moves`);
        assert.true(
          between(shrinking, covering, inTile),
          `${title} shrinks on each side that moves`,
        );
        assert.deepEqual(
          SIDES.map((side) => Math.round(back[side])),
          SIDES.map((side) => Math.round(inTile[side])),
          `${title} is back in its tile`,
        );
      }
    });
  }

  test("a new window ends the maximize, so that it shows", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    await click(the(windowNamed("One").querySelector(".nvp__window__maximize")));

    assert.true(hidden(windowNamed("Two")));

    notes.push("Three");
    await rerender();

    assert.dom(".nvp__tile-tree[data-maximized]").doesNotExist();
    assert.false(hidden(windowNamed("Two")));
    assert.false(hidden(windowNamed("Three")));
    assert
      .dom(windowNamed("One").querySelector(".nvp__window__maximize"))
      .hasAria("label", "Maximize");
  });

  test("a maximize that a new window ended stays ended when that window closes", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    await click(the(windowNamed("One").querySelector(".nvp__window__maximize")));

    notes.push("Three");
    await rerender();

    assert.dom(".nvp__tile-tree[data-maximized]").doesNotExist();

    notes.splice(notes.indexOf("Three"), 1);
    await rerender();

    assert.dom(".nvp__tile-tree[data-maximized]").doesNotExist();
    assert.false(hidden(windowNamed("Two")));
    assert
      .dom(windowNamed("One").querySelector(".nvp__window__maximize"))
      .hasAria("label", "Maximize");
  });

  test("a maximized window stays when another window closes", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    await click(the(windowNamed("One").querySelector(".nvp__window__maximize")));

    notes.splice(notes.indexOf("Three"), 1);
    await rerender();

    assert.dom(".nvp__tile-tree[data-maximized]").exists();
    assert.true(hidden(windowNamed("Two")));

    notes.splice(notes.indexOf("One"), 1);
    await rerender();

    assert.dom(".nvp__tile-tree[data-maximized]").doesNotExist("the closed window took it along");
    assert.false(hidden(windowNamed("Two")));

    notes.push("One");
    await rerender();

    assert
      .dom(".nvp__tile-tree[data-maximized]")
      .doesNotExist("it does not come back with the window");
  });

  test("a maximized window does not move", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note tile|>
          <Tile @title={{note}}>
            <button type="button" aria-label="{{note}} right" {{on "click" (fn tile.move "right")}}>
              right
            </button>
            <button type="button" aria-label="{{note}} turn" {{on "click" tile.rotate}}>
              turn
            </button>
          </Tile>
        </TileTree>
      </template>,
    );

    await click(the(windowNamed("One").querySelector(".nvp__window__maximize")));
    await click("[aria-label='One right']");
    await click("[aria-label='One turn']");
    await dragTo("One", "Two", 0.9, 0.5);

    assert.deepEqual(titles(), ["One", "Two"]);
    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.dom(".nvp__tile-tree__drop").isNotVisible("no drop preview");
  });

  test("only a tile with a title bar has a maximize button", async function (assert) {
    const notes = trackedArray(["One"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}} @decorations={{false}}>
            <FloatingWindow @title="Inner">Inner</FloatingWindow>
          </Tile>
        </TileTree>
      </template>,
    );

    assert.dom(".nvp__window__maximize").doesNotExist();
  });

  test("a tile with @maximizable={{false}} has no maximize button", async function (assert) {
    const notes = trackedArray(["One", "Two"]);
    const maximizable = (note: string) => note === "Two";

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}} @maximizable={{maximizable note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.dom(windowNamed("One").querySelector(".nvp__window__maximize")).doesNotExist();
    assert.dom(windowNamed("Two").querySelector(".nvp__window__maximize")).exists();
  });

  test("a window inside a tiled window floats", async function (assert) {
    const notes = trackedArray(["One"]);

    await render(
      <template>
        <TileTree @tiles={{notes}} style="width: 600px; height: 300px" as |note|>
          <Tile @title={{note}}>
            <FloatingWindow @title="Inner">Inner</FloatingWindow>
          </Tile>
        </TileTree>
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
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(stored(), { orientation: "horizontal", sizes: [50, 50], first: 0, second: 1 });

    notes.push("Three");
    await rerender();

    await triggerKeyEvent(".nvp__tile-tree__handle", "keydown", "ArrowRight", {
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
        <TileTree
          @tiles={{reloaded}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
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

  test("@defaultLayout keeps only the windows that are there", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    const defaultLayout = {
      orientation: "vertical",
      sizes: [30, 70],
      first: 5,
      second: { orientation: "horizontal", sizes: [50, 50], first: 0, second: 1 },
    } as const;

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @defaultLayout={{defaultLayout}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(
      shape(),
      ["horizontal", null, ["vertical", null, null]],
      "index 5 is gone, its split too, and Three split the last tile",
    );
    assert.deepEqual(titles(), ["One", "Two", "Three"]);
  });

  for (const [when, tiles, missing] of [
    ["one window is gone", ["One", "Two"], "at index 2. @tiles has 2."],
    ["the windows are not there yet", [], "at index 0, 1, 2. @tiles has 0."],
  ] as const) {
    test(`a saved window that is not in @tiles is an error: ${when}`, async function (assert) {
      const layout = {
        orientation: "horizontal",
        sizes: [20, 80],
        first: 0,
        second: { orientation: "vertical", sizes: [70, 30], first: 1, second: 2 },
      };
      const errors: string[] = [];

      store(layout);
      setupOnerror((error: Error) => errors.push(error.message));

      await render(
        <template>
          <TileTree
            @tiles={{tiles}}
            @storageKey={{STORAGE_KEY}}
            style="width: 600px; height: 400px"
            as |note|
          >
            <Tile @title={{note}}>{{note}}</Tile>
          </TileTree>
        </template>,
      );

      assert.strictEqual(errors.length, 1);
      assert.true(errors[0]?.includes(`"${STORAGE_KEY}"`), "names the key");
      assert.true(errors[0]?.includes(missing), errors[0]);
      assert.deepEqual(stored(), layout, "the saved layout stays");
    });
  }

  test("a layout that is not a layout is no layout", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    store({ orientation: "diagonal" });

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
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
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          @defaultLayout={{defaultLayout}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(shape(), ["vertical", null, ["horizontal", null, null]]);
    assert.deepEqual(titles(), ["One", "Two", "Three"]);

    /**
     * `#ember-testing` is scaled, so compare parts of the container, not pixels.
     */
    const container = the(find(".nvp__tile-tree")).getBoundingClientRect().height;
    const one = windowNamed("One").getBoundingClientRect().height;

    assert.strictEqual(Math.round((one / container) * 10), 2, "One has about 25% of the height");
  });

  test("a saved layout wins over @defaultLayout", async function (assert) {
    const notes = trackedArray(["One", "Two"]);

    store({ orientation: "horizontal", sizes: [50, 50], first: 1, second: 0 });

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          @defaultLayout={{hash orientation="vertical" sizes=(array 50 50) first=0 second=1}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(shape(), ["horizontal", null, null]);
    assert.true(
      windowNamed("Two").getBoundingClientRect().left <
        windowNamed("One").getBoundingClientRect().left,
      "Two is on the left, as saved",
    );
  });

  test("a layout with a window in two tiles is an error", async function (assert) {
    const notes = trackedArray(["One", "Two"]);
    const layout = { orientation: "horizontal", sizes: [50, 50], first: 0, second: 0 } as const;
    const errors: string[] = [];

    setupOnerror((error: Error) => errors.push(error.message));

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @defaultLayout={{layout}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.deepEqual(errors, [
      "Assertion Failed: A layout of <TileTree> has the same window in more than one tile, at index 0. Each index of @tiles can be in a layout once.",
    ]);
  });

  test("a saved layout with a window in two tiles is an error", async function (assert) {
    const notes = trackedArray(["One", "Two"]);
    const errors: string[] = [];

    store({
      orientation: "horizontal",
      sizes: [50, 50],
      first: 1,
      second: { orientation: "vertical", sizes: [50, 50], first: 0, second: 1 },
    });
    setupOnerror((error: Error) => errors.push(error.message));

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @storageKey={{STORAGE_KEY}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.strictEqual(errors.length, 1);
    assert.true(errors[0]?.includes("at index 1."), errors[0]);
  });

  test("a window that @defaultLayout does not place splits a tile", async function (assert) {
    const notes = trackedArray(["One", "Two", "Three"]);

    await render(
      <template>
        <TileTree
          @tiles={{notes}}
          @defaultLayout={{hash orientation="vertical" sizes=(array 50 50) first=0 second=1}}
          style="width: 600px; height: 400px"
          as |note|
        >
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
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
        <TileTree @tiles={{notes}} style="width: 600px; height: 400px" as |note|>
          <Tile @title={{note}}>{{note}}</Tile>
        </TileTree>
      </template>,
    );

    assert.strictEqual(localStorage.length, before);
  });
});
