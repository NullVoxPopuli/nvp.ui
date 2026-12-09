import { findAll, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import axe from "axe-core";

import { Tabs } from "#src/components/tabs.gts";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

import type { ForcedState } from "../helpers/force-state.ts";

const THEMES = ["theme-light", "theme-dark"] as const;
const VARIANTS = ["primary", "secondary", "danger"] as const;
const STATES = ["rest", "hover", "active", "focus-visible"] as const;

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

    return `${node.target.join(" ")}: ${data?.fgColor} on ${data?.bgColor} is ${data?.contrastRatio}:1 ${data?.messageKey ?? ""}`.trim();
  });
}

module("Tabs | contrast", function (hooks) {
  setupRenderingTest(hooks);
  setupForcedStates(hooks);

  for (const theme of THEMES) {
    for (const variant of VARIANTS) {
      for (const state of STATES) {
        test(`${theme}, ${variant}, ${state}: the text meets 4.5:1`, async function (assert) {
          await render(
            <template>
              <div class={{theme}} style="padding: 1rem">
                <Tabs @variant={{variant}} as |Tab|>
                  <Tab @label="Red" @content="Apple" />
                  <Tab @label="Purple" @content="Grape" />
                </Tabs>
              </div>
            </template>,
          );

          const tabs = findAll('[role="tab"]');
          const forced = FORCED[state];

          assert.strictEqual(tabs.length, 2, "both tabs rendered");

          if (forced) {
            for (const tab of tabs) forceState(tab, forced);
          }

          const tabsElement = tabs[0]?.closest(".nvp__tabs");

          if (!tabsElement) throw new Error("The tabs did not render");

          assert.deepEqual(await contrastOf(tabsElement), []);
        });
      }
    }
  }
});
