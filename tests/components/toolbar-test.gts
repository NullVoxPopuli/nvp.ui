import { click, focus, render, tab, triggerKeyEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { cell } from "ember-resources";

import { Button, ButtonGroup, Menu, ToggleButton, Toolbar } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

const bold = cell(false);
const toggleBold = () => (bold.current = !bold.current);

const Editor = <template>
  <button type="button" data-test="before">Before</button>
  <Toolbar aria-label="Text formatting">
    <ButtonGroup aria-label="Style">
      <ToggleButton
        data-test="bold"
        @pressed={{bold.current}}
        @onClick={{toggleBold}}
      >Bold</ToggleButton>
      <ToggleButton data-test="italic" @pressed={{false}}>Italic</ToggleButton>
    </ButtonGroup>
    <ButtonGroup aria-label="Alignment">
      <ToggleButton data-test="left" @pressed={{true}}>Left</ToggleButton>
      <ToggleButton data-test="right" @pressed={{false}}>Right</ToggleButton>
    </ButtonGroup>
    <ButtonGroup aria-label="Insert">
      <Button data-test="link">Link</Button>
      <Menu as |menu|>
        <menu.Trigger data-test="more">More</menu.Trigger>
        <menu.Content as |Items|>
          <Items.Item>Code</Items.Item>
        </menu.Content>
      </Menu>
    </ButtonGroup>
  </Toolbar>
  <button type="button" data-test="after">After</button>
</template>;

function press(key: string) {
  const focused = document.activeElement;

  if (!focused) throw new Error("Nothing has the focus");

  return triggerKeyEvent(focused, "keydown", key);
}

module("Toolbar", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  hooks.beforeEach(function () {
    bold.current = false;
  });

  test("is a toolbar with a name and an orientation", async function (assert) {
    await render(<template><Editor /></template>);

    assert.dom('[role="toolbar"]').hasAttribute("aria-label", "Text formatting");
    assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "horizontal");
    assert.dom('[role="toolbar"] [role="group"]').exists({ count: 3 });
    assert.dom('[role="group"][aria-label="Alignment"]').exists();
  });

  test("vertical toolbars say so", async function (assert) {
    await render(
      <template>
        <Toolbar @orientation="vertical" aria-label="Tools">
          <Button>Pen</Button>
        </Toolbar>
      </template>,
    );

    assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "vertical");
  });

  test("the arrow keys move the focus through all groups", async function (assert) {
    await render(<template><Editor /></template>);

    await focus('[data-test="bold"]');

    for (const name of ["italic", "left", "right", "link", "more"]) {
      await press("ArrowRight");
      assert.dom(`[data-test="${name}"]`).isFocused(`ArrowRight to ${name}`);
    }

    await press("ArrowRight");
    assert.dom('[data-test="more"]').isFocused("no wrap after the last control");

    await press("ArrowLeft");
    assert.dom('[data-test="link"]').isFocused("ArrowLeft goes back");
  });

  test("Home and End go to the first and the last control", async function (assert) {
    await render(<template><Editor /></template>);

    await focus('[data-test="left"]');

    await press("End");
    assert.dom('[data-test="more"]').isFocused();

    await press("Home");
    assert.dom('[data-test="bold"]').isFocused();
  });

  test("the toolbar is one tab stop, and remembers the last control", async function (assert) {
    await render(<template><Editor /></template>);

    await focus('[data-test="before"]');

    await tab();
    assert.dom('[data-test="bold"]').isFocused("Tab goes to the first control");

    await tab();
    assert.dom('[data-test="after"]').isFocused("Tab leaves the toolbar");

    await focus('[data-test="bold"]');
    await press("ArrowRight");
    await press("ArrowRight");
    assert.dom('[data-test="left"]').isFocused();

    await tab({ backwards: true });
    assert.dom('[data-test="before"]').isFocused("Shift+Tab leaves the toolbar");

    await tab();
    assert.dom('[data-test="left"]').isFocused("Tab comes back to the last control");
  });

  test("a ToggleButton in the toolbar toggles its pressed state", async function (assert) {
    await render(<template><Editor /></template>);

    assert.dom('[data-test="bold"]').hasAttribute("aria-pressed", "false");

    await click('[data-test="bold"]');

    assert.dom('[data-test="bold"]').hasAttribute("aria-pressed", "true");
    assert.dom('[data-test="left"]').hasAttribute("aria-pressed", "true");
  });
});
