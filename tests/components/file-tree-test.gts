import { tracked } from "@glimmer/tracking";
import {
  click,
  doubleClick,
  fillIn,
  find,
  findAll,
  focus,
  render,
  settled,
  tab,
  triggerEvent,
  triggerKeyEvent,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import axe from "axe-core";

import { FileTree } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

const ROW = ".nvp__file-tree__item";
const NAME_INPUT = ".nvp__file-tree__form input";
const PROBLEM = ".nvp__file-tree__problem";

const file = (path: string) => `.nvp__file-tree__file[data-path="${path}"]`;
const folder = (path: string) => `.nvp__file-tree__folder[data-path="${path}"]`;

function press(key: string) {
  const focused = document.activeElement;

  if (!focused) throw new Error("Nothing has the focus");

  return triggerKeyEvent(focused, "keydown", key);
}

function rowTexts() {
  return findAll(ROW).map((row) => row.querySelector(".nvp__file-tree__name")?.textContent?.trim());
}

module("FileTree", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);
  setupForcedStates(hooks);

  test("pinned files first, then folders, then files, each by name", async function (assert) {
    const files = [
      "b.js",
      "src/z.js",
      { path: "index.gjs", pinned: true },
      { path: "a.js" },
      "src/lib/util.js",
    ];

    await render(
      <template>
        <FileTree @files={{files}}>
          <:badge as |path|>{{if (eq path "index.gjs") "entry"}}</:badge>
        </FileTree>
      </template>,
    );

    assert.dom("nav.nvp__file-tree").hasAttribute("aria-label", "Files");
    assert.deepEqual(rowTexts(), ["index.gjs", "src", "lib", "util.js", "z.js", "a.js", "b.js"]);
    assert.dom(file("index.gjs")).hasText("index.gjs entry");
    assert.dom(file("a.js")).hasText("a.js");
  });

  test("a folder with only one folder in it shows as one row", async function (assert) {
    const files = ["a/b/c/one.js", "a/b/c/d/two.js", "a/b/c/d/three.js", "x/y.js"];

    await render(<template><FileTree @files={{files}} /></template>);

    assert.deepEqual(rowTexts(), ["a/b/c", "d", "three.js", "two.js", "one.js", "x", "y.js"]);
    assert.dom(folder("a/b/c")).exists("the row has the path of the last folder");

    await click(folder("a/b/c"));

    assert.deepEqual(rowTexts(), ["a/b/c", "x", "y.js"]);
  });

  test("a click opens a file, and the current file is marked", async function (assert) {
    const files = ["a.js", "b.js"];
    const current = tracked("a.js");
    const open = (path: string) => {
      assert.step(`open ${path}`);
      current.value = path;
    };

    await render(
      <template>
        <FileTree @files={{files}} @current={{current.value}} @onOpen={{open}} />
      </template>,
    );

    assert.dom(file("a.js")).hasAttribute("aria-current", "true");
    assert.dom(file("b.js")).doesNotHaveAttribute("aria-current");

    await click(file("b.js"));

    assert.verifySteps(["open b.js"]);
    assert.dom(file("b.js")).hasAttribute("aria-current", "true");
    assert.dom(file("a.js")).doesNotHaveAttribute("aria-current");
  });

  test("a folder holds its files in a nested list, and axe finds no problems", async function (assert) {
    const files = ["src/lib/util.js", "src/a.js", "b.js"];
    const noop = () => undefined;

    await render(
      <template>
        <FileTree @files={{files}} @current="src/a.js" @onRename={{noop}} @onRemove={{noop}} />
      </template>,
    );

    const itemOf = (selector: string) => find(selector)?.closest("li");
    const listOf = (selector: string) => itemOf(selector)?.parentElement;

    assert.true(
      listOf(file("b.js"))?.matches(".nvp__file-tree__list"),
      "a file at the top is in the top list",
    );
    assert.strictEqual(
      listOf(file("src/a.js"))?.closest("li"),
      itemOf(folder("src")),
      "a file is in a list inside the item of its folder",
    );
    assert.strictEqual(
      listOf(folder("src/lib"))?.closest("li"),
      itemOf(folder("src")),
      "a folder is in a list inside the item of its folder",
    );
    assert.strictEqual(listOf(file("src/lib/util.js"))?.closest("li"), itemOf(folder("src/lib")));
    assert.strictEqual(listOf(file("src/a.js"))?.tagName, "UL");
    assert.dom(listOf(file("src/a.js"))).doesNotHaveAttribute("role", "the nested list is a list");

    const nav = find("nav.nvp__file-tree");

    if (!nav) throw new Error("The tree did not render");

    const results = await axe.run(nav);

    assert.deepEqual(
      results.violations.map(
        (result) => `${result.id}: ${result.nodes.map((n) => n.html).join(" ")}`,
      ),
      [],
    );

    await click(folder("src"));

    assert.dom(file("src/a.js")).doesNotExist();
    assert
      .dom(itemOf(folder("src"))?.querySelector("ul") ?? null)
      .doesNotExist("a closed folder has no nested list");
  });

  test("a folder hides and shows its files", async function (assert) {
    const files = ["src/a.js", "b.js"];

    await render(<template><FileTree @files={{files}} /></template>);

    assert.dom(folder("src")).hasAttribute("aria-expanded", "true");
    assert.dom(file("src/a.js")).exists();

    await click(folder("src"));

    assert.dom(folder("src")).hasAttribute("aria-expanded", "false");
    assert.dom(file("src/a.js")).doesNotExist();
    assert.dom(file("b.js")).exists();

    await click(folder("src"));

    assert.dom(file("src/a.js")).exists();
  });

  test("without @on… arguments, no action buttons show", async function (assert) {
    const files = ["a.js"];

    await render(<template><FileTree @files={{files}} /></template>);

    assert.dom("[data-file-tree-add]").doesNotExist();
    assert.dom("[data-file-tree-import]").doesNotExist();
    assert.dom(".nvp__file-tree__action").doesNotExist();
  });

  test("a new file: a problem keeps the field open, and a good name closes it", async function (assert) {
    const files = ["a.js"];
    const add = (name: string) => {
      assert.step(`add ${name}`);

      return name === "a.js" ? "a.js is taken" : undefined;
    };

    await render(
      <template><FileTree @files={{files}} @onAdd={{add}} @newFileName="new.js" /></template>,
    );

    await click("[data-file-tree-add]");

    assert.dom(NAME_INPUT).hasValue("new.js");
    assert.dom(NAME_INPUT).isFocused();
    assert.dom(NAME_INPUT).hasAttribute("aria-label", "New file name");

    await fillIn(NAME_INPUT, "a.js");
    await triggerEvent(".nvp__file-tree__form", "submit");

    assert.verifySteps(["add a.js"]);
    assert.dom(PROBLEM).hasText("a.js is taken");
    assert.dom(NAME_INPUT).hasAttribute("aria-invalid", "true");

    await fillIn(NAME_INPUT, " b.js ");
    await triggerEvent(".nvp__file-tree__form", "submit");

    assert.verifySteps(["add b.js"]);
    assert.dom(NAME_INPUT).doesNotExist();
  });

  test("rename with the button or a double click; Escape cancels", async function (assert) {
    const files = ["src/a.js", { path: "index.gjs", pinned: true }];
    const rename = (from: string, to: string) => {
      assert.step(`rename ${from} ${to}`);

      return undefined;
    };

    await render(<template><FileTree @files={{files}} @onRename={{rename}} /></template>);

    assert.dom('[aria-label="Rename index.gjs"]').doesNotExist("a pinned file has no rename");

    await doubleClick(file("index.gjs"));

    assert.dom(NAME_INPUT).doesNotExist("a double click on a pinned file does nothing");

    await click('[aria-label="Rename src/a.js"]');

    assert.dom(NAME_INPUT).hasValue("src/a.js");
    assert.strictEqual(
      (find(NAME_INPUT) as HTMLInputElement).selectionStart,
      4,
      "the name is selected, not the folder",
    );

    await triggerKeyEvent(NAME_INPUT, "keydown", "Escape");

    assert.dom(NAME_INPUT).doesNotExist();

    await doubleClick(file("src/a.js"));
    await fillIn(NAME_INPUT, "src/b.js");
    await triggerEvent(".nvp__file-tree__form", "submit");

    assert.verifySteps(["rename src/a.js src/b.js"]);
    assert.dom(NAME_INPUT).doesNotExist();
  });

  test("delete asks first", async function (assert) {
    const files = ["a.js", { path: "index.gjs", pinned: true }];
    const remove = (path: string) => assert.step(`remove ${path}`);

    await render(<template><FileTree @files={{files}} @onRemove={{remove}} /></template>);

    assert.dom('[aria-label="Delete index.gjs"]').doesNotExist("a pinned file has no delete");

    await click('[aria-label="Delete a.js"]');

    assert.verifySteps([]);

    await click("[data-confirm]");

    assert.verifySteps(["remove a.js"]);
  });

  test("rows keep their state when @files changes", async function (assert) {
    const files = tracked<string[]>(["src/a.js", "b.js", "c.js"]);
    const noop = () => undefined;

    await render(
      <template>
        <FileTree @files={{files.value}} @onRename={{noop}} @onRemove={{noop}} />
      </template>,
    );

    const row = find(file("c.js"));

    await doubleClick(file("src/a.js"));
    await fillIn(NAME_INPUT, "src/typed.js");

    files.value = ["src/a.js", "b.js", "c.js", "d.js"];
    await settled();

    assert.strictEqual(find(file("c.js")), row, "the row is the same element");
    assert.dom(file("d.js")).exists();
    assert.dom(NAME_INPUT).hasValue("src/typed.js", "the name field keeps what was typed");
    assert.dom(NAME_INPUT).isFocused();

    await triggerKeyEvent(NAME_INPUT, "keydown", "Escape");
    await click('[aria-label="Delete b.js"]');

    assert.dom("[data-cancel]").isFocused();

    files.value = ["src/a.js", "b.js", "c.js", "d.js", "e.js"];
    await settled();

    assert.dom("[data-confirm]").exists("the delete confirm step stays open");
    assert.dom("[data-cancel]").isFocused("the focus stays in the confirm step");
  });

  test("after a rename or a new file, the focus goes to its row", async function (assert) {
    const files = tracked<string[]>(["src/a.js", "b.js"]);
    const rename = (from: string, to: string) => {
      files.value = files.value.map((path) => (path === from ? to : path));

      return undefined;
    };
    const add = (name: string) => {
      files.value = files.value.concat(name);

      return undefined;
    };

    await render(
      <template><FileTree @files={{files.value}} @onRename={{rename}} @onAdd={{add}} /></template>,
    );

    await click('[aria-label="Rename src/a.js"]');
    await fillIn(NAME_INPUT, "src/c.js");
    await triggerEvent(".nvp__file-tree__form", "submit");

    assert.dom(file("src/c.js")).isFocused("the renamed row has the focus");

    await click("[data-file-tree-add]");
    await fillIn(NAME_INPUT, "d.js");
    await triggerEvent(".nvp__file-tree__form", "submit");

    assert.dom(file("d.js")).isFocused("the new row has the focus");

    await press("ArrowUp");
    assert.dom(file("b.js")).isFocused("the arrow keys go on from the new row");
  });

  test("Escape in the name field gives the focus back to what opened it", async function (assert) {
    const files = ["a.js", "b.js"];
    const noop = () => undefined;

    await render(
      <template><FileTree @files={{files}} @onRename={{noop}} @onAdd={{noop}} /></template>,
    );

    await doubleClick(file("b.js"));
    await press("Escape");

    assert.dom(NAME_INPUT).doesNotExist();
    assert.dom(file("b.js")).isFocused();

    await click("[data-file-tree-add]");
    await press("Escape");

    assert.dom("[data-file-tree-add]").isFocused();
  });

  test("a click outside the name field closes it and leaves the focus there", async function (assert) {
    const files = ["a.js", "b.js"];
    const noop = () => undefined;

    await render(
      <template>
        <FileTree @files={{files}} @onRename={{noop}} />
        <button type="button" data-test="outside">Outside</button>
      </template>,
    );

    await doubleClick(file("b.js"));
    await focus('[data-test="outside"]');

    assert.dom(NAME_INPUT).doesNotExist();
    assert.dom('[data-test="outside"]').isFocused();
  });

  test("after a delete, the focus goes to the next row, or else the one before", async function (assert) {
    const files = tracked<string[]>(["a.js", "b.js", "c.js"]);
    const remove = (path: string) => {
      files.value = files.value.filter((p) => p !== path);
    };

    await render(<template><FileTree @files={{files.value}} @onRemove={{remove}} /></template>);

    await click('[aria-label="Delete b.js"]');
    await click("[data-confirm]");

    assert.dom(file("b.js")).doesNotExist();
    assert.dom(file("c.js")).isFocused("the next row");

    await click('[aria-label="Delete c.js"]');
    await click("[data-confirm]");

    assert.dom(file("a.js")).isFocused("the row before, when there is no next row");
  });

  test("import from the file picker or a drop, and show a problem", async function (assert) {
    const files = ["a.js"];
    const onImport = async (picked: File[]) => {
      await Promise.resolve();
      assert.step(`import ${picked.map((f) => f.name).join(",")}`);

      return picked.some((f) => f.name === "a.js") ? "a.js is already here" : undefined;
    };

    await render(<template><FileTree @files={{files}} @onImport={{onImport}} /></template>);

    const input = find("[data-file-tree-import]") as HTMLInputElement;
    const fromPicker = new DataTransfer();

    fromPicker.items.add(new File(["x"], "b.js"));
    input.files = fromPicker.files;
    await triggerEvent(input, "change");

    assert.verifySteps(["import b.js"]);
    assert.dom(PROBLEM).doesNotExist();
    assert.strictEqual(
      input.value,
      "",
      "the picker is cleared, so the same file can be picked again",
    );

    const dropped = new DataTransfer();

    dropped.items.add(new File(["x"], "a.js"));

    await triggerEvent(".nvp__file-tree", "dragover", { dataTransfer: dropped });

    assert.dom(".nvp__file-tree").hasAttribute("data-drop-target", "true");

    await triggerEvent(".nvp__file-tree", "drop", { dataTransfer: dropped });

    assert.verifySteps(["import a.js"]);
    assert.dom(".nvp__file-tree").doesNotHaveAttribute("data-drop-target");
    assert.dom(PROBLEM).hasText("a.js is already here");
  });

  test("the list is one tab stop, and Tab goes to the current file", async function (assert) {
    const files = ["a.js", "b.js", "c.js"];
    const noop = () => undefined;

    await render(
      <template>
        <button type="button" data-test="before">Before</button>
        <FileTree @files={{files}} @current="b.js" @onRename={{noop}} @onRemove={{noop}} />
        <button type="button" data-test="after">After</button>
      </template>,
    );

    await focus('[data-test="before"]');

    await tab();
    assert.dom(file("b.js")).isFocused("Tab goes to the current file");

    await tab();
    assert.dom('[data-test="after"]').isFocused("Tab leaves the tree");

    await focus(file("b.js"));
    await press("ArrowDown");
    await tab({ backwards: true });
    assert.dom('[data-test="before"]').isFocused("Shift+Tab leaves the tree");

    await tab();
    assert.dom(file("c.js")).isFocused("Tab comes back to the last row");
  });

  test("Up and Down go to the next row, Left and Right to the buttons in a row", async function (assert) {
    const files = ["src/a.js", "b.js"];
    const noop = () => undefined;

    await render(
      <template><FileTree @files={{files}} @onRename={{noop}} @onRemove={{noop}} /></template>,
    );

    await focus(folder("src"));

    await press("ArrowDown");
    assert.dom(file("src/a.js")).isFocused();

    await press("ArrowDown");
    assert.dom(file("b.js")).isFocused("Down skips the buttons of the row");

    await press("ArrowRight");
    assert.dom('[aria-label="Rename b.js"]').isFocused();

    await press("ArrowRight");
    assert.dom('[aria-label="Delete b.js"]').isFocused();

    await press("ArrowLeft");
    await press("ArrowLeft");
    assert.dom(file("b.js")).isFocused();

    await press("ArrowUp");
    assert.dom(file("src/a.js")).isFocused();

    await press("ArrowUp");
    assert.dom(folder("src")).isFocused();
  });

  test("Right opens a folder, Left closes it, and Left on a file goes to its folder", async function (assert) {
    const files = ["src/lib/util.js", "src/a.js"];

    await render(<template><FileTree @files={{files}} /></template>);

    await focus(file("src/lib/util.js"));

    await press("ArrowLeft");
    assert.dom(folder("src/lib")).isFocused("Left goes to the folder of the file");

    await press("ArrowLeft");
    assert.dom(folder("src/lib")).hasAttribute("aria-expanded", "false");
    assert.dom(file("src/lib/util.js")).doesNotExist();
    assert.dom(folder("src/lib")).isFocused();

    await press("ArrowLeft");
    assert.dom(folder("src")).isFocused("Left on a closed folder goes to its folder");
    assert.dom(folder("src")).hasAttribute("aria-expanded", "true");

    await focus(folder("src/lib"));
    await press("ArrowRight");
    assert.dom(folder("src/lib")).hasAttribute("aria-expanded", "true");
    assert.dom(folder("src/lib")).isFocused();

    await press("ArrowRight");
    assert.dom(folder("src/lib")).isFocused("Right on an open folder does nothing");
  });

  test("the arrow keys in the name field do not move the focus", async function (assert) {
    const files = ["a.js", "b.js"];
    const rename = () => undefined;

    await render(<template><FileTree @files={{files}} @onRename={{rename}} /></template>);

    await doubleClick(file("a.js"));

    for (const key of ["ArrowDown", "ArrowUp", "ArrowLeft", "ArrowRight", "Home", "End"]) {
      await press(key);
      assert.dom(NAME_INPUT).isFocused(`${key} keeps the focus in the field`);
    }
  });

  test("the focus ring is inside rows and actions", async function (assert) {
    const files = ["src/a.js", "b.js"];
    const add = () => undefined;

    await render(<template><FileTree @files={{files}} @onAdd={{add}} /></template>);

    for (const selector of [file("b.js"), folder("src"), "[data-file-tree-add]"]) {
      const element = find(selector);

      if (!element) throw new Error(`${selector} did not render`);

      forceState(element, "focus-visible");

      const shadows = getComputedStyle(element).boxShadow.split(/,(?![^(]*\))/);

      assert.true(
        shadows.every((shadow) => shadow.includes("inset")),
        `${selector} has only inset rings: ${shadows.join(",")}`,
      );
    }
  });
});
