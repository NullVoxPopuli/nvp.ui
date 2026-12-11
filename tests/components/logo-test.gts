import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { EmberLogo, GitHubLogo } from "#src/index.ts";

module("Logos", function (hooks) {
  setupRenderingTest(hooks);

  test("each logo is as tall as the text and keeps its shape", async function (assert) {
    await render(
      <template>
        <p style="font-size: 20px" data-test-text>
          <EmberLogo data-test-ember />
          <GitHubLogo data-test-github />
        </p>
      </template>,
    );

    /**
     * The test container is scaled, so sizes are measured against the scale of the paragraph.
     */
    const text = find("[data-test-text]") as HTMLElement;
    const scale = text.getBoundingClientRect().width / text.offsetWidth;
    const size = (selector: string) => {
      const box = (find(selector) as Element).getBoundingClientRect();

      return [Math.round(box.width / scale), Math.round(box.height / scale)];
    };

    assert.deepEqual(size("[data-test-ember]"), [Math.round((20 * 519) / 201), 20]);
    assert.deepEqual(size("[data-test-github]"), [20, 20]);
    assert.dom("[data-test-ember]").hasAttribute("aria-hidden", "true");
    assert.dom("[data-test-github]").hasAttribute("fill", "currentColor");
  });

  test("the Ember logo has only the colors of the Ember brand", async function (assert) {
    await render(
      <template>
        <EmberLogo data-test-default />
        <EmberLogo @color="black" data-test-black />
        <EmberLogo @color="white" data-test-white />
        <EmberLogo fill="hotpink" data-test-caller />
      </template>,
    );

    assert.dom("[data-test-default]").hasAttribute("fill", "#DB3122");
    assert.dom("[data-test-black]").hasAttribute("fill", "#212121");
    assert.dom("[data-test-white]").hasAttribute("fill", "#FDFDFD");
    assert.dom("[data-test-caller]").hasAttribute("fill", "#DB3122");
  });

  test("attributes from the caller win", async function (assert) {
    await render(
      <template><EmberLogo role="img" aria-label="Ember" aria-hidden="false" /></template>,
    );

    assert.dom("svg").hasAttribute("aria-hidden", "false");
    assert.dom("svg").hasAria("label", "Ember");
  });
});
