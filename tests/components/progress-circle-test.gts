import { tracked } from "@glimmer/tracking";
import { render, rerender } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { ProgressCircle } from "#src/components/progress-circle.gts";

const RING = 2 * Math.PI * 60;

function offset() {
  const ring = document.querySelectorAll(".nvp_progress-circle circle")[1];

  return Number(ring?.getAttribute("stroke-dashoffset"));
}

module("ProgressCircle", function (hooks) {
  setupRenderingTest(hooks);

  test("it is a named progressbar with the value as a percent", async function (assert) {
    await render(
      <template><ProgressCircle @value={{25}} @color="red" aria-label="Upload" /></template>,
    );

    assert.dom(".nvp_progress-circle").hasAttribute("role", "progressbar");
    assert.dom(".nvp_progress-circle").hasAttribute("aria-label", "Upload");
    assert.dom(".nvp_progress-circle").hasAttribute("aria-valuenow", "25");
    assert.dom(".nvp_progress-circle").hasAttribute("aria-valuetext", "25%");
  });

  test("the ring fills to the value", async function (assert) {
    const value = tracked(25);

    await render(
      <template>
        <ProgressCircle @value={{value.value}} @color="red" aria-label="Upload" />
      </template>,
    );

    assert.strictEqual(offset(), RING * 0.75);

    value.value = 100;
    await rerender();

    assert.strictEqual(offset(), 0);
  });

  test("the SVG scales by its viewBox", async function (assert) {
    await render(
      <template><ProgressCircle @value={{25}} @color="red" aria-label="Upload" /></template>,
    );

    const svg = document.querySelector<SVGSVGElement>(".nvp_progress-circle svg");
    const circle = document.querySelector(".nvp_progress-circle circle");
    const width = () => circle?.getBoundingClientRect().width ?? 0;

    assert.strictEqual(svg?.viewBox.baseVal?.width, 200);

    const full = width();

    svg?.setAttribute("width", "100");
    svg?.setAttribute("height", "100");

    assert.strictEqual(width() / full, 0.5, "the ring shrinks with the SVG");
  });

  test("the styles come from the stylesheet, not from each circle", async function (assert) {
    await render(
      <template>
        <ProgressCircle @value={{25}} @color="red" aria-label="One" />
        <ProgressCircle @value={{50}} @color="blue" aria-label="Two" />
      </template>,
    );

    assert.dom(".nvp_progress-circle style").doesNotExist();
    assert.dom(".nvp_progress-circle .nvp_progress").hasStyle({ position: "absolute" });
    assert.dom("[aria-label=Two] circle").hasStyle({ transitionProperty: "stroke-dashoffset" });
  });
});
