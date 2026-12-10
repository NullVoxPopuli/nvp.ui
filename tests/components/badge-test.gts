import { click, find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import axe from "axe-core";

import { Badge } from "#src/index.ts";

const THEMES = ["theme-light", "theme-dark"] as const;
const VARIANTS = ["default", "primary", "secondary", "danger"] as const;

module("Badge", function (hooks) {
  setupRenderingTest(hooks);

  test("renders the text in a span", async function (assert) {
    await render(
      <template>
        <Badge>Passing</Badge>
      </template>,
    );

    assert.dom("span.nvp__badge").hasText("Passing");
    assert.dom(".nvp__badge").doesNotHaveAttribute("data-variant");
    assert.dom(".nvp__badge__start").doesNotExist();
    assert.dom(".nvp__badge__end").doesNotExist();
    assert.dom(".nvp__badge button").doesNotExist();
  });

  test("@variant sets data-variant", async function (assert) {
    await render(
      <template>
        <Badge @variant="danger">Failing</Badge>
      </template>,
    );

    assert.dom(".nvp__badge").hasAttribute("data-variant", "danger");
  });

  test("the start and end blocks go around the text", async function (assert) {
    await render(
      <template>
        <Badge>
          <:start><svg data-test-start></svg></:start>
          <:default>TypeScript</:default>
          <:end><svg data-test-end></svg></:end>
        </Badge>
      </template>,
    );

    const parts = find(".nvp__badge")?.children;

    assert.strictEqual(parts?.[0]?.className, "nvp__badge__start");
    assert.strictEqual(parts?.[1]?.className, "nvp__badge__text");
    assert.strictEqual(parts?.[2]?.className, "nvp__badge__end");
    assert.dom(".nvp__badge__start [data-test-start]").exists();
    assert.dom(".nvp__badge__end [data-test-end]").exists();
  });

  test("@start and @end take strings", async function (assert) {
    await render(
      <template>
        <Badge @start="✨" @end="!">New</Badge>
      </template>,
    );

    assert.dom(".nvp__badge__start").hasText("✨");
    assert.dom(".nvp__badge__end").hasText("!");
  });

  test("the button block renders an nvp.ui Button after the text", async function (assert) {
    const remove = () => assert.step("remove");

    await render(
      <template>
        <Badge>
          <:default>ember</:default>
          <:button as |Button|>
            <Button aria-label="Remove ember" @onClick={{remove}}>x</Button>
          </:button>
        </Badge>
      </template>,
    );

    assert.dom(".nvp__badge > :last-child").hasClass("nvp__badge__button");
    assert
      .dom(".nvp__badge__button button.nvp__button")
      .hasAttribute("type", "button")
      .hasAttribute("data-variant", "bare")
      .hasAria("label", "Remove ember");

    await click(".nvp__badge__button button");

    assert.verifySteps(["remove"]);
  });

  test("the button keeps the Button args, such as @disabled", async function (assert) {
    const remove = () => assert.step("remove");

    await render(
      <template>
        <Badge>
          <:default>ember</:default>
          <:button as |Button|>
            <Button aria-label="Remove ember" @disabled="Locked" @onClick={{remove}}>x</Button>
          </:button>
        </Badge>
      </template>,
    );

    await click(".nvp__badge__button button");

    assert.dom(".nvp__badge__button button").hasAttribute("aria-disabled");
    assert.verifySteps([]);
  });

  for (const theme of THEMES) {
    for (const variant of VARIANTS) {
      test(`${theme}, ${variant}: the text meets 4.5:1`, async function (assert) {
        await render(
          <template>
            <div class={{theme}} style="padding: 1rem">
              <Badge @variant={{variant}}>Passing</Badge>
            </div>
          </template>,
        );

        const badge = find(".nvp__badge");

        if (!badge) throw new Error("The badge did not render");

        const results = await axe.run(badge, { runOnly: ["color-contrast"] });
        const failures = results.violations.concat(results.incomplete);

        assert.deepEqual(
          failures.flatMap((result) => result.nodes.map((node) => node.html)),
          [],
        );
      });
    }
  }
});
