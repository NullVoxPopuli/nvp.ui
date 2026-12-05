import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import axe from "axe-core";

import { Button } from "#src/index.ts";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

import type { ForcedState } from "../helpers/force-state.ts";

const THEMES = ["theme-light", "theme-dark"] as const;
const VARIANTS = ["default", "primary", "secondary", "danger", "bare"] as const;

/**
 * WCAG 1.4.3 does not ask for contrast on a disabled control,
 * so `@disabled` is not in this list.
 */
const STATES = ["rest", "hover", "active", "focus-visible", "pressed"] as const;

type State = (typeof STATES)[number];

const FORCED: Partial<Record<State, ForcedState>> = {
  hover: "hover",
  active: "active",
  "focus-visible": "focus-visible",
};

/**
 * An `incomplete` result means that axe could not find the colors,
 * so it is a failure too: the test must not pass without a check.
 */
async function contrastOf(element: Element) {
  const results = await axe.run(element, { runOnly: ["color-contrast"] });
  const nodes = results.violations.concat(results.incomplete).flatMap((result) => result.nodes);

  return nodes.map((node) => {
    const data = node.any[0]?.data as
      | { fgColor?: string; bgColor?: string; contrastRatio?: number; messageKey?: string }
      | undefined;

    return `${data?.fgColor} on ${data?.bgColor} is ${data?.contrastRatio}:1 ${data?.messageKey ?? ""}`.trim();
  });
}

/**
 * axe cannot find the background behind transformed text, and reports `bgOverlap`.
 * The scale of the text on `:active` does not change its colors.
 */
function setupNoTextTransform(hooks: NestedHooks) {
  const style = document.createElement("style");

  style.textContent = ".nvp__button__text { transform: none !important; }";

  hooks.before(() => void document.head.append(style));
  hooks.after(() => style.remove());
}

module("Button | contrast", function (hooks) {
  setupRenderingTest(hooks);
  setupForcedStates(hooks);
  setupNoTextTransform(hooks);

  for (const theme of THEMES) {
    for (const variant of VARIANTS) {
      for (const state of STATES) {
        test(`${theme}, ${variant}, ${state}: the text meets 4.5:1`, async function (assert) {
          const pressed = state === "pressed" ? "true" : undefined;

          await render(
            <template>
              <div class={{theme}} style="padding: 1rem">
                <Button @variant={{variant}} aria-pressed={{pressed}}>Save changes</Button>
              </div>
            </template>,
          );

          const button = find(".nvp__button");
          const forced = FORCED[state];

          if (!button) throw new Error("The button did not render");

          if (forced) forceState(button, forced);

          assert.deepEqual(await contrastOf(button), []);
        });
      }
    }
  }
});
