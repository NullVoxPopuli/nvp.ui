import { tracked } from "@glimmer/tracking";
import { find, render, rerender } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Spinner } from "#src/index.ts";

function get(selector: string): Element {
  const element = find(selector);

  if (!element) throw new Error(`No element matches ${selector}`);

  return element;
}

module("Spinner", function (hooks) {
  setupRenderingTest(hooks);

  test("is an indeterminate progressbar by default", async function (assert) {
    await render(<template><Spinner /></template>);

    assert.dom('[role="progressbar"]').hasAria("label", "Loading");
    assert.dom(".nvp__spinner").hasAttribute("data-indeterminate");
    assert.dom(".nvp__spinner").doesNotHaveAria("valuenow");
    assert.dom(".nvp__spinner").doesNotHaveAria("valuemin");
    assert.dom(".nvp__spinner").doesNotHaveAria("valuemax");
    assert.dom(".nvp__spinner").hasAttribute("data-size", "medium");
    assert.dom(".nvp__spinner").hasAttribute("data-speed", "normal");
  });

  test("takes a size and a speed", async function (assert) {
    await render(<template><Spinner @size="large" @speed="fast" /></template>);

    assert.dom(".nvp__spinner").hasAttribute("data-size", "large");
    assert.dom(".nvp__spinner").hasAttribute("data-speed", "fast");
  });

  test("a speed changes the turn duration", async function (assert) {
    await render(
      <template>
        <Spinner @speed="slow" id="slow" />
        <Spinner @speed="fast" id="fast" />
      </template>,
    );

    const duration = (id: string) =>
      parseFloat(getComputedStyle(get(`#${id} svg`)).animationDuration);

    assert.true(duration("slow") > duration("fast"), "slow turns slower than fast");
  });

  test("a size changes the box", async function (assert) {
    await render(
      <template>
        <Spinner @size="small" id="small" />
        <Spinner @size="large" id="large" />
      </template>,
    );

    const width = (id: string) => get(`#${id}`).getBoundingClientRect().width;

    assert.true(width("large") > width("small"), "large is wider than small");
  });

  test("shows progress", async function (assert) {
    const progress = tracked(30);

    await render(<template><Spinner @progress={{progress.value}} /></template>);

    assert.dom(".nvp__spinner").doesNotHaveAttribute("data-indeterminate");
    assert.dom(".nvp__spinner").hasAria("valuemin", "0");
    assert.dom(".nvp__spinner").hasAria("valuemax", "100");
    assert.dom(".nvp__spinner").hasAria("valuenow", "30");
    assert.dom(".nvp__spinner__arc").hasAttribute("stroke-dasharray", "30 70");

    progress.value = 75;
    await rerender();

    assert.dom(".nvp__spinner").hasAria("valuenow", "75");
    assert.dom(".nvp__spinner__arc").hasAttribute("stroke-dasharray", "75 25");
  });

  test("keeps progress between 0 and 100", async function (assert) {
    const progress = tracked(150);

    await render(<template><Spinner @progress={{progress.value}} /></template>);

    assert.dom(".nvp__spinner").hasAria("valuenow", "100");
    assert.dom(".nvp__spinner__arc").hasAttribute("stroke-dasharray", "100 0");

    progress.value = -20;
    await rerender();

    assert.dom(".nvp__spinner").hasAria("valuenow", "0");
    assert.dom(".nvp__spinner__arc").hasAttribute("stroke-dasharray", "0 100");
  });

  test("progress 0 is a known value", async function (assert) {
    await render(<template><Spinner @progress={{0}} /></template>);

    assert.dom(".nvp__spinner").hasAria("valuenow", "0");
    assert.dom(".nvp__spinner").doesNotHaveAttribute("data-indeterminate");
  });

  test("a label replaces the default name", async function (assert) {
    await render(<template><Spinner aria-label="Uploading photos" /></template>);

    assert.dom(".nvp__spinner").hasAria("label", "Uploading photos");
  });
});
