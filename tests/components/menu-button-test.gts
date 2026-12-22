import { trackedObject } from "@ember/reactive/collections";
import { click, focus, render, triggerKeyEvent, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { MenuButton } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

/**
 * Callbacks get the whole action, but the tests only need its id.
 */
interface Picked {
  id: string;
}

const actions = [
  {
    id: "merge",
    title: "Create a merge commit",
    label: "Merge pull request",
    description: "All commits from this branch will be added to the base branch.",
  },
  {
    id: "squash",
    title: "Squash and merge",
    description: "The commits from this branch will be combined into one commit.",
  },
  {
    id: "rebase",
    title: "Rebase and merge",
    description: "Not allowed on this repository.",
    disabled: true,
  },
];

const ACTION = ".nvp__menu-button__action";
const TOGGLE = ".nvp__menu-button__toggle";
const ITEM = ".nvp__menu-button__item";

module("MenuButton", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  test("is a labeled group of two buttons", async function (assert) {
    await render(
      <template>
        <MenuButton @actions={{actions}} @label="Merge" @menuLabel="Choose merge method" />
      </template>,
    );

    assert.dom(".nvp__menu-button").hasAttribute("role", "group");
    assert.dom(".nvp__menu-button").hasAttribute("aria-label", "Merge");
    assert.dom(`${ACTION}`).hasTagName("button");
    assert.dom(`${ACTION}`).hasText("Merge pull request");
    assert.dom(TOGGLE).hasTagName("button");
    assert.dom(TOGGLE).hasAttribute("aria-label", "Choose merge method");
    assert.dom(TOGGLE).hasAttribute("aria-haspopup", "menu");
    assert.dom(TOGGLE).hasAttribute("aria-expanded", "false");
  });

  test("an unknown @selected falls back to the first action", async function (assert) {
    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @selected="gone"
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    assert.dom(ACTION).hasText("Merge pull request");
  });

  test("the fallback skips a disabled first action", async function (assert) {
    const rebaseFirst = actions.slice(2).concat(actions.slice(0, 2));

    await render(
      <template>
        <MenuButton @actions={{rebaseFirst}} @label="Merge" @menuLabel="Choose merge method" />
      </template>,
    );

    assert.dom(ACTION).hasText("Merge pull request");

    await click(TOGGLE);

    assert.dom(`${ITEM}[aria-checked="true"]`).hasText(/Create a merge commit/);
  });

  test("the main button calls @onClick, and shows the current action", async function (assert) {
    const run = () => assert.step("run");

    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @selected="squash"
          @onClick={{run}}
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    assert.dom(ACTION).hasText("Squash and merge");

    await click(ACTION);

    assert.verifySteps(["run"]);
  });

  test("the menu lists the actions as radio items", async function (assert) {
    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @selected="squash"
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    await click(TOGGLE);

    assert.dom(TOGGLE).hasAttribute("aria-expanded", "true");
    assert
      .dom('[role="menu"]')
      .hasAttribute("aria-labelledby", document.querySelector(TOGGLE)?.id ?? "");
    assert.dom(ITEM).exists({ count: 3 });
    assert.dom(`${ITEM}[role="menuitemradio"]`).exists({ count: 3 });

    const [merge, squash, rebase] = document.querySelectorAll(ITEM);

    assert.dom(merge).hasAttribute("aria-checked", "false");
    assert.dom(squash).hasAttribute("aria-checked", "true");
    assert.dom(rebase).hasAttribute("aria-checked", "false");
    assert.dom(rebase).hasAttribute("aria-disabled", "true");
    assert.dom(merge).doesNotHaveAttribute("aria-disabled");

    const title = document.getElementById(squash?.getAttribute("aria-labelledby") ?? "");
    const description = document.getElementById(squash?.getAttribute("aria-describedby") ?? "");

    assert.dom(title).hasText("Squash and merge");
    assert
      .dom(description)
      .hasText("The commits from this branch will be combined into one commit.");
  });

  test("picking an item changes the current action and does not run it", async function (assert) {
    const state = trackedObject({ selected: "merge" });
    const select = (action: Picked) => {
      assert.step(`select ${action.id}`);
      state.selected = action.id;
    };
    const run = () => assert.step(`run ${state.selected}`);

    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @selected={{state.selected}}
          @onSelect={{select}}
          @onClick={{run}}
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    await click(TOGGLE);
    await click(`${ITEM}:nth-child(2)`);

    assert.verifySteps(["select squash"]);
    assert.dom(ITEM).doesNotExist("the menu closes");
    assert.dom(ACTION).hasText("Squash and merge");

    await click(ACTION);

    assert.verifySteps(["run squash"]);
  });

  test("a disabled item cannot be picked and keeps the menu open", async function (assert) {
    const select = (action: Picked) => assert.step(`select ${action.id}`);

    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @onSelect={{select}}
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    await click(TOGGLE);
    await click(`${ITEM}[aria-disabled]`);

    assert.verifySteps([]);
    assert.dom(ITEM).exists({ count: 3 });
    assert.dom(ACTION).hasText("Merge pull request");
  });

  test("the keyboard moves through the items and picks one", async function (assert) {
    const select = (action: Picked) => assert.step(`select ${action.id}`);

    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @onSelect={{select}}
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    await focus(TOGGLE);
    await click(TOGGLE);

    /**
     * The menu moves the focus on the native toggle event,
     * which fires after the popover is shown.
     */
    await waitUntil(() => document.activeElement?.matches(`${ITEM}:nth-child(1)`));

    assert.dom(`${ITEM}:nth-child(1)`).isFocused();

    await triggerKeyEvent(`${ITEM}:nth-child(1)`, "keydown", "ArrowDown");

    assert.dom(`${ITEM}:nth-child(2)`).isFocused();

    await click(`${ITEM}:nth-child(2)`);

    assert.verifySteps(["select squash"]);
  });

  test("a disabled control does not run and does not open the menu", async function (assert) {
    const run = () => assert.step("run");

    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @onClick={{run}}
          @disabled="Checks have not passed"
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    assert.dom(ACTION).hasAttribute("aria-disabled");
    assert.dom(ACTION).doesNotHaveAttribute("disabled");
    assert.dom(".nvp__button__disabled-reason").hasText("Checks have not passed");
    assert.dom(TOGGLE).isDisabled();
    assert.dom(TOGGLE).hasAttribute("aria-disabled", "true");

    await click(ACTION);

    assert.verifySteps([]);
    assert.dom(TOGGLE).hasAttribute("aria-expanded", "false");
    assert.dom(ITEM).doesNotExist();
  });

  test("@variant colors both buttons", async function (assert) {
    await render(
      <template>
        <MenuButton
          @actions={{actions}}
          @variant="danger"
          @label="Merge"
          @menuLabel="Choose merge method"
        />
      </template>,
    );

    assert.dom(ACTION).hasAttribute("data-variant", "danger");
    assert.dom(TOGGLE).hasAttribute("data-variant", "danger");
  });

  test("the default and menu blocks replace the label and the items", async function (assert) {
    const state = trackedObject({ selected: "squash" });
    const run = () => assert.step(`run ${state.selected}`);
    const pickMerge = () => {
      assert.step("choose merge");
      state.selected = "merge";
    };
    const pickSquash = () => assert.step("choose squash");
    const edit = () => assert.step("edit settings");
    const isMerge = () => state.selected === "merge";
    const isSquash = () => state.selected === "squash";

    await render(
      <template>
        <MenuButton @onClick={{run}} @label="Merge" @menuLabel="Choose merge method">
          <:default>Merge: <strong>{{state.selected}}</strong></:default>
          <:menu as |Items|>
            <Items.Choice @checked={{(isMerge)}} @onSelect={{pickMerge}}>Merge commit</Items.Choice>
            <Items.Choice
              @checked={{(isSquash)}}
              @description="One commit"
              @onSelect={{pickSquash}}
            >Squash</Items.Choice>
            <Items.Choice @checked={{false}} @disabled={{true}}>Rebase</Items.Choice>
            <Items.Separator />
            <Items.Item @onSelect={{edit}}>Merge settings</Items.Item>
          </:menu>
        </MenuButton>
      </template>,
    );

    assert.dom(ACTION).hasText("Merge: squash");

    await click(TOGGLE);

    assert.dom(ITEM).exists({ count: 3 });
    assert.dom(`${ITEM}:nth-child(2)`).hasAttribute("aria-checked", "true");
    assert.dom(`${ITEM}:nth-child(2) .nvp__menu-button__description`).hasText("One commit");
    assert.dom(".nvp__menu__separator").exists();

    await click(`${ITEM}:nth-child(3)`);

    assert.dom(ITEM).exists("a disabled choice keeps the menu open");

    await click(`${ITEM}:nth-child(1)`);
    await click(ACTION);

    assert.verifySteps(["choose merge", "run merge"]);
    assert.dom(ACTION).hasText("Merge: merge");

    await click(TOGGLE);
    await click(".nvp__menu__item:not(.nvp__menu-button__item)");

    assert.verifySteps(["edit settings"]);
  });
});
