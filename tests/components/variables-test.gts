import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button } from "#src/index.ts";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

/**
 * The computed color of a CSS color, read from a probe element
 * in the same place, so both go through the same color math.
 */
function colorOf(css: string, parent: Element) {
  const probe = document.createElement("div");

  probe.style.borderTop = `1px solid ${css}`;
  parent.append(probe);

  const color = getComputedStyle(probe).borderTopColor;

  probe.remove();

  return color;
}

module("variables.css", function (hooks) {
  setupRenderingTest(hooks);

  for (const [theme, text] of [
    ["theme-light", "#121212"],
    ["theme-dark", "#ffffff"],
  ] as const) {
    test(`${theme}: the tooltip border is made from the text color of the theme`, async function (assert) {
      await render(
        <template>
          <div class={{theme}}>
            <Button @tooltip="A hint">Click me</Button>
          </div>
        </template>,
      );

      const tooltip = find(".nvp__button__tooltip");
      const arrow = find(".nvp__button__tooltip .arrow");
      const container = find(`.${theme}`);

      if (!tooltip || !arrow || !container) throw new Error("The tooltip did not render");

      const expected = colorOf(`color-mix(in oklab, ${text} 25%, transparent)`, container);

      assert.strictEqual(getComputedStyle(tooltip).borderTopColor, expected, "tooltip");
      assert.strictEqual(getComputedStyle(arrow).borderTopColor, expected, "arrow");
    });
  }

  module("focus ring", function (hooks) {
    setupForcedStates(hooks);

    test("--ring-color and --ring-size set on a subtree change its rings", async function (assert) {
      await render(
        <template>
          <div style="--ring-color: rgb(0, 128, 0); --ring-size: 3px; color-scheme: light">
            <Button>Outer</Button>
            <span class="inset" style="box-shadow: var(--ring-shadow-inset)">Inset</span>
          </div>
        </template>,
      );

      const outer = find(".nvp__button");
      const inset = find(".inset");

      if (!outer || !inset) throw new Error("The elements did not render");

      forceState(outer, "focus-visible");

      assert.strictEqual(
        getComputedStyle(outer).boxShadow,
        "rgb(255, 255, 255) 0px 0px 0px 2px, rgb(0, 128, 0) 0px 0px 0px 3px",
      );
      assert.strictEqual(
        getComputedStyle(inset).boxShadow,
        "rgb(0, 128, 0) 0px 0px 0px 1px inset, rgb(255, 255, 255) 0px 0px 0px 2px inset",
      );
    });
  });
});
