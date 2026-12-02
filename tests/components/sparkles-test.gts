import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Sparkles } from "#src/index.ts";

/**
 * A test cannot turn on `prefers-reduced-motion: reduce`,
 * so this reads the loaded rules instead:
 * every rule that moves a star must be inside
 * `@media (prefers-reduced-motion: no-preference)`.
 */
const MOTION = ["animation", "transition", "transform", "translate", "scale", "rotate"];

function isSparklesRule(rule: CSSStyleRule) {
  let current: CSSRule | null = rule;

  while (current) {
    if (current instanceof CSSStyleRule && current.selectorText.includes("nvp__sparkles")) {
      return true;
    }

    current = current.parentRule;
  }

  return false;
}

function insideNoPreference(rule: CSSRule) {
  let current = rule.parentRule;

  while (current) {
    if (
      current instanceof CSSMediaRule &&
      current.conditionText.includes("prefers-reduced-motion: no-preference")
    ) {
      return true;
    }

    current = current.parentRule;
  }

  return false;
}

function collectStyleRules(rules: CSSRuleList, into: CSSStyleRule[]) {
  for (const rule of rules) {
    if (rule instanceof CSSStyleRule) into.push(rule);
    if ("cssRules" in rule) collectStyleRules(rule.cssRules as CSSRuleList, into);
  }

  return into;
}

function sparklesMotionRules() {
  const found: CSSStyleRule[] = [];

  for (const sheet of document.styleSheets) {
    for (const rule of collectStyleRules(sheet.cssRules, [])) {
      if (!isSparklesRule(rule)) continue;

      const moves = MOTION.some((property) => rule.style.getPropertyValue(property) !== "");

      if (moves) found.push(rule);
    }
  }

  return found;
}

module("Sparkles", function (hooks) {
  setupRenderingTest(hooks);

  test("it is decorative and does not change the layout", async function (assert) {
    await render(
      <template>
        <p><span data-test-plain>New</span></p>
        <p><Sparkles data-test-sparkles>New</Sparkles></p>
      </template>,
    );

    assert.dom("[data-test-sparkles]").hasText("New");
    assert.dom("[data-test-sparkles] svg").exists({ count: 3 });

    for (const star of document.querySelectorAll("[data-test-sparkles] svg")) {
      assert.dom(star).hasAttribute("aria-hidden", "true");
    }

    const plain = find("[data-test-plain]")?.getBoundingClientRect();
    const sparkles = find("[data-test-sparkles]")?.getBoundingClientRect();

    assert.strictEqual(sparkles?.width, plain?.width, "same width");
    assert.strictEqual(sparkles?.height, plain?.height, "same height");
  });

  test("the stars use the --sparkles-* colors", async function (assert) {
    await render(
      <template>
        <Sparkles
          data-test-sparkles
          style="--sparkles-color: rgb(1, 2, 3); --sparkles-accent-color: rgb(4, 5, 6)"
        >New</Sparkles>
      </template>,
    );

    assert.dom('[data-test-sparkles] [data-at="start"]').hasStyle({ fill: "rgb(1, 2, 3)" });
    assert.dom('[data-test-sparkles] [data-at="top"]').hasStyle({ fill: "rgb(4, 5, 6)" });
    assert.dom('[data-test-sparkles] [data-at="end"]').hasStyle({ fill: "rgb(1, 2, 3)" });
  });

  test("all motion is behind prefers-reduced-motion: no-preference", async function (assert) {
    await render(
      <template>
        <Sparkles>new</Sparkles>
      </template>,
    );

    const rules = sparklesMotionRules();

    assert.ok(rules.length > 0, "the sparkles styles are loaded");

    for (const rule of rules) {
      assert.true(insideNoPreference(rule), rule.selectorText);
    }
  });
});
