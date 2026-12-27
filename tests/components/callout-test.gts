import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import axe from "axe-core";

import { Callout } from "#src/index.ts";

const THEMES = ["theme-light", "theme-dark"] as const;
const VARIANTS = {
  tip: "Tip",
  important: "Important",
  warning: "Warning",
  danger: "Danger",
} as const;

type Variant = keyof typeof VARIANTS;

module("Callout", function (hooks) {
  setupRenderingTest(hooks);

  for (const [name, title] of Object.entries(VARIANTS)) {
    const variant = name as Variant;

    test(`${variant}: has its own title and a hidden icon`, async function (assert) {
      await render(
        <template>
          <Callout @variant={{variant}}>Read this</Callout>
        </template>,
      );

      assert
        .dom(".nvp__callout")
        .hasAttribute("role", "note")
        .hasAttribute("data-variant", variant);
      assert.dom(".nvp__callout__title").hasText(title);
      assert.dom(".nvp__callout__content").hasText("Read this");
      assert.dom(".nvp__callout__title svg").exists({ count: 1 }).hasAria("hidden", "true");
    });
  }

  test("each variant has a different icon", async function (assert) {
    const variants = Object.keys(VARIANTS) as Variant[];

    await render(
      <template>
        {{#each variants as |variant|}}
          <Callout @variant={{variant}} data-test={{variant}}>Read this</Callout>
        {{/each}}
      </template>,
    );

    const icons = variants.map((variant) => find(`[data-test="${variant}"] svg`)?.innerHTML);

    assert.strictEqual(new Set(icons).size, variants.length);
  });

  test("@title replaces the default title", async function (assert) {
    await render(
      <template>
        <Callout @variant="warning" @title="Back up first">Read this</Callout>
      </template>,
    );

    assert.dom(".nvp__callout__title").hasText("Back up first");
  });

  test("the content adds no margin at the edges of the box", async function (assert) {
    await render(
      <template>
        <Callout @variant="tip"><p>One</p><p>Two</p></Callout>
      </template>,
    );

    assert.dom(".nvp__callout p:first-child").hasStyle({ marginTop: "0px" });
    assert.dom(".nvp__callout p:last-child").hasStyle({ marginBottom: "0px" });
  });

  for (const theme of THEMES) {
    for (const name of Object.keys(VARIANTS)) {
      const variant = name as Variant;

      test(`${theme}, ${variant}: the text meets 4.5:1`, async function (assert) {
        await render(
          <template>
            <div class={{theme}} style="padding: 1rem">
              <Callout @variant={{variant}}>Read this</Callout>
            </div>
          </template>,
        );

        const callout = find(".nvp__callout");

        if (!callout) throw new Error("The callout did not render");

        const results = await axe.run(callout, { runOnly: ["color-contrast"] });
        const failures = results.violations.concat(results.incomplete);

        assert.deepEqual(
          failures.flatMap((result) => result.nodes.map((node) => node.html)),
          [],
        );
      });
    }
  }
});
