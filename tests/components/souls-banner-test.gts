import { tracked } from "@glimmer/tracking";
import { render, rerender } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { SoulsBanner } from "#src/index.ts";

import { insideNoPreference, motionRules } from "../helpers/motion-rules.ts";

module("SoulsBanner", function (hooks) {
  setupRenderingTest(hooks);

  test("it is a Banner: a status live region in the top layer", async function (assert) {
    await render(
      <template>
        <SoulsBanner @isShowing={{true}}>You died</SoulsBanner>
      </template>,
    );

    assert.dom(".nvp__banner.nvp__souls-banner").hasAttribute("role", "status");
    assert.dom(".nvp__souls-banner").hasAttribute("data-showing");
    assert.true(
      document.querySelector(".nvp__souls-banner")?.matches(":popover-open"),
      "the banner is an open popover",
    );
    assert.dom(".nvp__souls-banner").hasStyle({ pointerEvents: "none" });
  });

  test("there is no echo by default", async function (assert) {
    await render(
      <template>
        <SoulsBanner @isShowing={{true}}>You died</SoulsBanner>
      </template>,
    );

    assert.dom(".nvp__souls-banner__echo").doesNotExist();
    assert.dom(".nvp__souls-banner").hasStyle({ textShadow: "none" });
  });

  test("with @echo, screen readers still read the message once", async function (assert) {
    await render(
      <template>
        <SoulsBanner @isShowing={{true}} @echo={{true}}>Humanity restored</SoulsBanner>
      </template>,
    );

    assert.dom(".nvp__souls-banner__message").hasText("Humanity restored");
    assert.dom(".nvp__souls-banner__echo").hasText("Humanity restored");
    assert.dom(".nvp__souls-banner__echo").hasAttribute("aria-hidden", "true");
    assert.dom(".nvp__souls-banner__echo").hasAttribute("inert");
  });

  test("the message shows in capital letters, in the source case", async function (assert) {
    await render(
      <template>
        <SoulsBanner @isShowing={{true}}>You died</SoulsBanner>
      </template>,
    );

    assert.dom(".nvp__souls-banner").hasStyle({ textTransform: "uppercase" });
    assert.dom(".nvp__souls-banner__message").hasText("You died");
  });

  test("@color sets the color of the message", async function (assert) {
    const color = tracked<string | undefined>("rgb(1, 2, 3)");

    await render(
      <template>
        <SoulsBanner @isShowing={{true}} @color={{color.value}}>Victory achieved</SoulsBanner>
      </template>,
    );

    assert.dom(".nvp__souls-banner__message").hasStyle({ color: "rgb(1, 2, 3)" });

    color.value = "rgb(4, 5, 6)";
    await rerender();

    assert.dom(".nvp__souls-banner__message").hasStyle({ color: "rgb(4, 5, 6)" });

    color.value = undefined;
    await rerender();

    assert.dom(".nvp__souls-banner__message").hasStyle({ color: "rgb(210, 35, 44)" });
  });

  test("the band is not the Banner band", async function (assert) {
    await render(
      <template>
        <SoulsBanner @isShowing={{true}}>You died</SoulsBanner>
      </template>,
    );

    assert.dom(".nvp__souls-banner").hasStyle({
      borderTopWidth: "0px",
      borderBottomWidth: "0px",
      backdropFilter: "none",
      boxShadow: "none",
    });
  });

  test("all motion is behind prefers-reduced-motion: no-preference", async function (assert) {
    await render(
      <template>
        <SoulsBanner @isShowing={{true}}>You died</SoulsBanner>
      </template>,
    );

    const rules = motionRules("nvp__souls-banner");

    assert.ok(rules.length > 0, "the souls banner styles are loaded");

    for (const rule of rules) {
      assert.true(insideNoPreference(rule), rule.selectorText);
    }
  });
});
