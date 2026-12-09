import { click, find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Tabs } from "#src/components/tabs.gts";

/**
 * The distance from the top of the panel to the top of its text.
 */
function textOffset() {
  const panel = find('[role="tabpanel"]');

  if (!panel) throw new Error("The panel did not render");

  const range = document.createRange();

  range.selectNodeContents(panel);

  const text = range.getClientRects()[0];

  if (!text) throw new Error("The panel has no text");

  return text.top - panel.getBoundingClientRect().top;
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

  test("the panel text has the same space around it in each way to write a tab", async function (assert) {
    await render(
      <template>
        <Tabs as |Tab|>
          <Tab @label="Arguments" @content="Apple" />
          <Tab @label="Default block"><p>Banana</p></Tab>
          <Tab>
            <:button>Named blocks</:button>
            <:content><p>Cherry</p></:content>
          </Tab>
        </Tabs>
      </template>,
    );

    const expected = textOffset();

    await click('[role="tab"]:nth-of-type(2)');
    assert.strictEqual(textOffset(), expected, "default block");

    await click('[role="tab"]:nth-of-type(3)');
    assert.strictEqual(textOffset(), expected, "named blocks");
  });
});
