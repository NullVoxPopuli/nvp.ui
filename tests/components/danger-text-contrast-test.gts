import { click, fillIn, find, render, triggerEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import axe from "axe-core";

import { FileTree } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

const THEMES = ["theme-light", "theme-dark"] as const;

/**
 * Danger text can be on the page or on a surface with the button color,
 * such as a panel next to the buttons.
 */
const SURFACES = {
  page: "var(--color-page-background)",
  "button color": "var(--button-color)",
} as const;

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

module("Danger text | contrast", function (hooks) {
  setupRenderingTest(hooks);

  for (const theme of THEMES) {
    for (const [name, background] of Object.entries(SURFACES)) {
      test(`${theme}, on the ${name}: --color-danger-text meets 4.5:1`, async function (assert) {
        const style = `padding: 1rem; background: ${background}`;

        await render(
          <template>
            <div class={{theme}}>
              <p style={{style}}><span style="color: var(--color-danger-text)">Not saved</span></p>
            </div>
          </template>,
        );

        const text = find("span");

        if (!text) throw new Error("The text did not render");

        assert.deepEqual(await contrastOf(text), []);
      });
    }
  }
});

module("FileTree | contrast", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  for (const theme of THEMES) {
    test(`${theme}: the problem text meets 4.5:1`, async function (assert) {
      const files = ["a.js"];
      const add = () => "a.js is taken";

      await render(
        <template>
          <div class={{theme}} style="padding: 1rem">
            <FileTree @files={{files}} @onAdd={{add}} @newFileName="new.js" />
          </div>
        </template>,
      );

      await click("[data-file-tree-add]");
      await fillIn(".nvp__file-tree__form input", "a.js");
      await triggerEvent(".nvp__file-tree__form", "submit");

      const problem = find(".nvp__file-tree__problem");

      if (!problem) throw new Error("The problem did not render");

      assert.deepEqual(await contrastOf(problem), []);
    });
  }
});
