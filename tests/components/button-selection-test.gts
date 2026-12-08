import { click, findAll, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Tabs } from "#src/components/tabs.gts";
import { Button, FileTree, InlineConfirmButton, Menu, ToggleButton } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

/**
 * A drag across a toolbar or a double click on a button
 * must not highlight the labels.
 */
module("Button text selection", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  test("no button text can be selected", async function (assert) {
    const files = Array.of("index.gjs", "src/util.js");
    const noop = () => {};

    await render(
      <template>
        <Button>Save</Button>
        <ToggleButton @pressed={{false}}>Bold</ToggleButton>
        <InlineConfirmButton @onConfirm={{noop}}>Delete</InlineConfirmButton>
        <Tabs as |Tab|>
          <Tab @label="Red" @content="Apple" />
        </Tabs>
        <Menu as |menu|>
          <menu.Trigger>Actions</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>One</Items.Item>
          </menu.Content>
        </Menu>
        <FileTree @files={{files}} />
      </template>,
    );

    await click(".nvp__menu__trigger");
    await click(".nvp__inline-confirm-button__trigger");

    const buttons = findAll('button, [role="menuitem"], [role="tab"]');
    const selectable = buttons
      .filter((button) => getComputedStyle(button).userSelect !== "none")
      .map((button) => button.outerHTML.slice(0, 80));

    assert.true(buttons.length > 10, `checked ${buttons.length} buttons`);
    assert.deepEqual(selectable, []);
  });
});
