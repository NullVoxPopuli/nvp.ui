import { click, find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Tabs } from "#src/components/tabs.gts";

function panelHeight() {
  const panel = find('[role="tabpanel"]');

  if (!panel) throw new Error("The panel did not render");

  return panel.getBoundingClientRect().height;
}

module("Tabs", function (hooks) {
  setupRenderingTest(hooks);

  test("@label and @content", async function (assert) {
    await render(
      <template>
        <Tabs as |Tab|>
          <Tab @label="Red" @content="Apple" />
          <Tab @label="Yellow" @content="Banana" />
        </Tabs>
      </template>,
    );

    assert.dom('[role="tab"]').exists({ count: 2 });
    assert.dom('[role="tabpanel"]').hasText("Apple");

    await click('[role="tab"]:nth-of-type(2)');

    assert.dom('[role="tabpanel"]').hasText("Banana");
  });

  test("@label with the default block for the content", async function (assert) {
    await render(
      <template>
        <Tabs as |Tab|>
          <Tab @label="Red">Apple</Tab>
          <Tab @label="Yellow">Banana</Tab>
        </Tabs>
      </template>,
    );

    assert.dom('[role="tab"]').exists({ count: 2 });
    assert.dom('[role="tabpanel"]').hasText("Apple");
  });

  test("named blocks for the button and the content", async function (assert) {
    await render(
      <template>
        <Tabs as |Tab|>
          <Tab>
            <:button>Red</:button>
            <:content>Apple</:content>
          </Tab>
        </Tabs>
      </template>,
    );

    assert.dom('[role="tab"]').hasText("Red");
    assert.dom('[role="tabpanel"]').hasText("Apple");
  });

  test("the panel has the same height in each way to write a tab", async function (assert) {
    await render(
      <template>
        <Tabs as |Tab|>
          <Tab @label="Arguments" @content="Apple" />
          <Tab @label="Default block"><p>Apple</p></Tab>
          <Tab>
            <:button>Named blocks</:button>
            <:content><p>Apple</p></:content>
          </Tab>
        </Tabs>
      </template>,
    );

    const expected = panelHeight();

    await click('[role="tab"]:nth-of-type(2)');
    assert.strictEqual(panelHeight(), expected, "default block");

    await click('[role="tab"]:nth-of-type(3)');
    assert.strictEqual(panelHeight(), expected, "named blocks");
  });

  for (const orientation of ["left", "right"] as const) {
    test(`@orientation="${orientation}": the panel is at least as tall as the tabs`, async function (assert) {
      await render(
        <template>
          <Tabs @orientation={{orientation}} as |Tab|>
            <Tab @label="Red" @content="Apple" />
            <Tab @label="Purple" @content="Blueberries" />
            <Tab @label="Yellow" @content="Banana" />
          </Tabs>
        </template>,
      );

      const tablist = find('[role="tablist"]');

      if (!tablist) throw new Error("The tab list did not render");

      assert.strictEqual(panelHeight(), tablist.getBoundingClientRect().height);
    });
  }
});
