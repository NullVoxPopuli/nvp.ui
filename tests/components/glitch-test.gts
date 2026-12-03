import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Glitch } from "#src/index.ts";

/**
 * A test cannot turn on `prefers-reduced-motion: reduce`,
 * so this reads the loaded rules instead:
 * every rule that moves a copy must be inside
 * `@media (prefers-reduced-motion: no-preference)`.
 */
const MOTION = [
  "animation",
  "transition",
  "transform",
  "translate",
  "scale",
  "rotate",
  "clip-path",
];

function isGlitchRule(rule: CSSStyleRule) {
  let current: CSSRule | null = rule;

  while (current) {
    if (current instanceof CSSStyleRule && current.selectorText.includes("nvp__glitch")) {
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

function glitchMotionRules() {
  const found: CSSStyleRule[] = [];

  for (const sheet of document.styleSheets) {
    for (const rule of collectStyleRules(sheet.cssRules, [])) {
      if (!isGlitchRule(rule)) continue;

      const moves = MOTION.some((property) => rule.style.getPropertyValue(property) !== "");

      if (moves) found.push(rule);
    }
  }

  return found;
}

module("Glitch", function (hooks) {
  setupRenderingTest(hooks);

  test("it is read once and does not change the layout", async function (assert) {
    await render(
      <template>
        <p><span data-test-plain style="display: inline-block">Error</span></p>
        <p><Glitch data-test-glitch>Error</Glitch></p>
      </template>,
    );

    assert.dom("[data-test-glitch] .nvp__glitch__content").hasText("Error");
    assert.dom("[data-test-glitch] .nvp__glitch__copy").exists({ count: 2 });

    for (const copy of document.querySelectorAll("[data-test-glitch] .nvp__glitch__copy")) {
      assert.dom(copy).hasAttribute("aria-hidden", "true");
      assert.dom(copy).hasAttribute("inert");
    }

    const plain = find("[data-test-plain]")?.getBoundingClientRect();
    const glitch = find("[data-test-glitch]")?.getBoundingClientRect();

    assert.strictEqual(glitch?.width, plain?.width, "same width");
    assert.strictEqual(glitch?.height, plain?.height, "same height");
  });

  test("links in the copies are not in the tab order", async function (assert) {
    await render(
      <template>
        <Glitch><a href="#" data-test-link>Error</a></Glitch>
      </template>,
    );

    assert.dom("[data-test-link]").exists({ count: 3 });

    let focusable = 0;

    for (const link of document.querySelectorAll("[data-test-link]")) {
      if (!link.closest("[inert]")) focusable++;
    }

    assert.strictEqual(focusable, 1);
  });

  test("the copies use the --glitch-* colors", async function (assert) {
    await render(
      <template>
        <Glitch
          data-test-glitch
          style="--glitch-color: rgb(1, 2, 3); --glitch-accent-color: rgb(4, 5, 6)"
        >Error</Glitch>
      </template>,
    );

    assert.dom('[data-test-glitch] [data-at="before"]').hasStyle({ color: "rgb(1, 2, 3)" });
    assert.dom('[data-test-glitch] [data-at="after"]').hasStyle({ color: "rgb(4, 5, 6)" });
  });

  test("it is inline-block, so the transforms apply", async function (assert) {
    await render(
      <template>
        <Glitch data-test-glitch>Error</Glitch>
      </template>,
    );

    assert.dom("[data-test-glitch]").hasStyle({ display: "inline-block" });
    assert.dom("[data-test-glitch] .nvp__glitch__content").hasStyle({ display: "inline-block" });
  });

  test("all motion is behind prefers-reduced-motion: no-preference", async function (assert) {
    await render(
      <template>
        <Glitch>Error</Glitch>
      </template>,
    );

    const rules = glitchMotionRules();

    assert.ok(rules.length > 0, "the glitch styles are loaded");

    for (const rule of rules) {
      assert.true(insideNoPreference(rule), rule.selectorText);
    }
  });
});
