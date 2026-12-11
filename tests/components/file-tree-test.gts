import { tracked } from "@glimmer/tracking";
import {
  click,
  doubleClick,
  fillIn,
  find,
  findAll,
  render,
  triggerEvent,
  triggerKeyEvent,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { FileTree } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

const ROW = ".nvp__file-tree__item";
const NAME_INPUT = ".nvp__file-tree__form input";
const PROBLEM = ".nvp__file-tree__problem";

const file = (path: string) => `.nvp__file-tree__file[data-path="${path}"]`;
const folder = (path: string) => `.nvp__file-tree__folder[data-path="${path}"]`;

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
