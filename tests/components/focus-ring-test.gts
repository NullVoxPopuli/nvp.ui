import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button } from "#src/index.ts";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

function focused(selector: string) {
  const element = find(selector);

  if (!element) throw new Error(`${selector} did not render`);

  forceState(element, "focus-visible");

  return getComputedStyle(element);
}

module("focus.css | focus ring", function (hooks) {
  setupRenderingTest(hooks);
  setupForcedStates(hooks);

  test("the ring keeps the radius of a pill", async function (assert) {
    await render(
      <template>
        <div class="theme-light">
          <button type="button" class="pill" style="border-radius: 9999px">Pill</button>
        </div>
      </template>,
    );

    const pill = focused(".pill");

    assert.strictEqual(pill.borderTopLeftRadius, "9999px");
    assert.notStrictEqual(pill.boxShadow, "none", "the pill has a ring");
  });

  test("the ring keeps the radius of a round focusable element", async function (assert) {
    await render(
      <template>
        <div class="theme-light">
          <span class="round" tabindex="0" style="border-radius: 50%">A</span>
        </div>
      </template>,
    );

    const round = focused(".round");

    assert.strictEqual(round.borderTopLeftRadius, "50%");
    assert.notStrictEqual(round.boxShadow, "none", "the round element has a ring");
  });

  test("a Button keeps its ring", async function (assert) {
    await render(
      <template>
        <div class="theme-light">
          <Button>Button</Button>
        </div>
      </template>,
    );

    assert.notStrictEqual(focused(".nvp__button").boxShadow, "none");
  });

  test('a tabindex="-1" container focused from code has no ring', async function (assert) {
    await render(
      <template>
        <div class="theme-light">
          <div class="container" tabindex="-1">content</div>
        </div>
      </template>,
    );

    const container = focused(".container");

    assert.strictEqual(container.boxShadow, "none");
    assert.strictEqual(container.zIndex, "auto");
  });
});
