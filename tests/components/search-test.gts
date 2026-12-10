import { tracked } from "@glimmer/tracking";
import { trackedArray } from "@ember/reactive/collections";
import { click, fillIn, find, render, triggerKeyEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button, Dialog, Search, Window, WindowContainer } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

import type { SearchItem } from "#src/index.ts";

const FRUITS: SearchItem[] = [
  { label: "Apple", description: "Red or green" },
  { label: "Banana", description: "Yellow" },
  { label: "Cherry" },
];

const query = tracked("");
const matching = () =>
  FRUITS.filter((fruit) => fruit.label.toLowerCase().includes(query.value.toLowerCase()));
const setQuery = (value: string) => (query.value = value);

const INPUT = ".nvp__search__input";
const OPTION = '[role="option"]';

module("Search", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  hooks.beforeEach(function () {
    query.value = "";
  });

  test("is a named combobox over a list of the items", async function (assert) {
    await render(<template><Search @items={{FRUITS}} @label="Find a fruit" /></template>);

    assert.dom(INPUT).hasAttribute("role", "combobox");
    assert.dom(INPUT).hasAttribute("aria-label", "Find a fruit");
    assert.dom(INPUT).hasAttribute("placeholder", "Find a fruit");
    assert.dom('[role="listbox"]').exists();
    assert.dom(OPTION).exists({ count: 3 });
    assert.dom(`${OPTION}:first-child .nvp__search__label`).hasText("Apple");
    assert.dom(`${OPTION}:first-child .nvp__search__description`).hasText("Red or green");
    assert.dom(`${OPTION}:last-child .nvp__search__description`).doesNotExist();
    assert.dom('[role="status"]').hasText("3 results");
  });

  test("the caller filters the items with the query", async function (assert) {
    await render(<template><Search @items={{(matching)}} @onQueryChange={{setQuery}} /></template>);

    assert.dom(INPUT).hasAttribute("aria-label", "Search");

    await fillIn(INPUT, "an");

    assert.strictEqual(query.value, "an");
    assert.dom(OPTION).exists({ count: 1 });
    assert.dom(OPTION).hasText("Banana Yellow");
    assert.dom('[role="status"]').hasText("1 result");

    await fillIn(INPUT, "kiwi");

    assert.dom(OPTION).doesNotExist();
    assert.dom('[role="status"]').hasText("No results for “kiwi”");
  });

  test("the arrow keys move the active result, and Enter picks it", async function (assert) {
    const pick = (item: SearchItem) => assert.step(item.label);

    await render(<template><Search @items={{FRUITS}} @onSelect={{pick}} /></template>);

    await triggerKeyEvent(INPUT, "keydown", "ArrowDown");
    await triggerKeyEvent(INPUT, "keydown", "ArrowDown");

    const active = find(`${OPTION}[aria-selected="true"]`);

    assert.dom(active).hasText("Banana Yellow");
    assert.dom(INPUT).hasAttribute("aria-activedescendant", active?.id ?? "");

    await triggerKeyEvent(INPUT, "keydown", "Enter");

    assert.verifySteps(["Banana"]);
  });

  test("Enter with no active result picks the first result", async function (assert) {
    const pick = (item: SearchItem) => assert.step(item.label);

    await render(<template><Search @items={{FRUITS}} @onSelect={{pick}} /></template>);
    await triggerKeyEvent(INPUT, "keydown", "Enter");

    assert.verifySteps(["Apple"]);
  });

  test("a click picks a result", async function (assert) {
    const pick = (item: SearchItem) => assert.step(item.label);

    await render(<template><Search @items={{FRUITS}} @onSelect={{pick}} /></template>);
    await click(`${OPTION}:last-child`);

    assert.verifySteps(["Cherry"]);
  });

  test("the clear button empties the field and focuses it", async function (assert) {
    const change = (value: string) => assert.step(`query: ${value}`);

    await render(<template><Search @items={{FRUITS}} @onQueryChange={{change}} /></template>);

    assert.dom(".nvp__search__clear").doesNotExist();

    await fillIn(INPUT, "ch");
    await click(".nvp__search__clear");

    assert.dom(INPUT).hasValue("");
    assert.dom(INPUT).isFocused();
    assert.dom(".nvp__search__clear").doesNotExist();
    assert.verifySteps(["query: ch", "query: "]);
  });

  test("an item with an href is a link", async function (assert) {
    const items = [{ label: "Docs", href: "/docs" }];

    await render(<template><Search @items={{items}} /></template>);

    assert.dom(`a${OPTION}`).hasAttribute("href", "/docs");
  });

  test("the item block renders each result", async function (assert) {
    await render(
      <template>
        <Search @items={{FRUITS}}>
          <:item as |fruit|><b>{{fruit.label}}</b></:item>
        </Search>
      </template>,
    );

    assert.dom(`${OPTION} b`).exists({ count: 3 });
    assert.dom(".nvp__search__label").doesNotExist();
  });

  test("@autofocus puts the focus in the field when a dialog opens", async function (assert) {
    await render(
      <template>
        <Dialog as |d|>
          <Button data-test="open" @onClick={{d.open}}>Commands</Button>
          <d.Dialog @title="Commands">
            <Search @items={{FRUITS}} @autofocus={{true}} />
          </d.Dialog>
        </Dialog>
      </template>,
    );

    await click('[data-test="open"]');

    assert.dom(INPUT).isFocused();
  });

  test("works in a tile of a WindowContainer", async function (assert) {
    const windows = trackedArray([{ kind: "search" }, { kind: "Apple" }]);
    const open = (item: SearchItem) => windows.push({ kind: item.label });
    const titleOf = (item: { kind: string }) => (item.kind === "search" ? "Search" : item.kind);

    await render(
      <template>
        <div style="height: 30rem">
          <WindowContainer @windows={{windows}} as |item|>
            <Window @title={{titleOf item}}>
              {{#if (eq item.kind "search")}}
                <Search @items={{FRUITS}} @onSelect={{open}} />
              {{/if}}
            </Window>
          </WindowContainer>
        </div>
      </template>,
    );

    assert.dom(".nvp__window-container .nvp__window .nvp__search").exists();

    await triggerKeyEvent(INPUT, "keydown", "ArrowUp");
    await triggerKeyEvent(INPUT, "keydown", "Enter");

    assert.dom(".nvp__window").exists({ count: 3 });
    assert.deepEqual(
      windows.map((item) => item.kind),
      ["search", "Apple", "Cherry"],
    );
  });
});
