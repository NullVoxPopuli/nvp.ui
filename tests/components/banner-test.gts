import { tracked } from "@glimmer/tracking";
import { render, rerender } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Banner } from "#src/index.ts";

module("Banner", function (hooks) {
  setupRenderingTest(hooks);

  test("it is a status live region in the top layer", async function (assert) {
    await render(
      <template>
        <Banner @isShowing={{true}}>URL copied</Banner>
      </template>,
    );

    assert.dom(".nvp__banner").hasAttribute("role", "status");
    assert.dom(".nvp__banner").hasText("URL copied");
    assert.dom(".nvp__banner").hasAttribute("data-variant", "info");
    assert.true(
      document.querySelector(".nvp__banner")?.matches(":popover-open"),
      "the banner is an open popover",
    );
  });

  test("@isShowing shows and hides the message, and the banner stays", async function (assert) {
    const showing = tracked(false);

    await render(
      <template>
        <Banner @isShowing={{showing.value}}>URL copied</Banner>
      </template>,
    );

    const banner = document.querySelector<HTMLElement>(".nvp__banner");

    assert.dom(banner).doesNotHaveAttribute("data-showing");

    showing.value = true;
    await rerender();

    assert.dom(banner).hasAttribute("data-showing");
    assert.dom(banner).hasStyle({ visibility: "visible" });

    showing.value = false;
    await rerender();

    assert.dom(banner).doesNotHaveAttribute("data-showing");
    assert.strictEqual(
      document.querySelector(".nvp__banner"),
      banner,
      "the live region is the same element",
    );
  });

  test("the hidden banner leaves the accessibility tree after the fade", async function (assert) {
    await render(
      <template>
        <Banner @isShowing={{false}}>URL copied</Banner>
      </template>,
    );

    for (const animation of document.getAnimations()) animation.finish();

    assert.dom(".nvp__banner").hasStyle({ visibility: "hidden", opacity: "0" });
  });

  test("the page under the banner takes the clicks", async function (assert) {
    await render(
      <template>
        <Banner @isShowing={{true}}>Saved</Banner>
      </template>,
    );

    assert.dom(".nvp__banner").hasStyle({ pointerEvents: "none" });
  });

  test("@variant sets the color of the edges", async function (assert) {
    await render(
      <template>
        <Banner @variant="success" @isShowing={{true}}>Saved</Banner>
      </template>,
    );

    assert.dom(".nvp__banner").hasAttribute("data-variant", "success");
  });
});
