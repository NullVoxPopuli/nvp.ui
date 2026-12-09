import { tracked } from "@glimmer/tracking";
import { render, rerender, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Space } from "#src/index.ts";

import type { SpaceScene } from "#src/index.ts";

const SCENES: SpaceScene[] = ["starfield", "nebula", "warp", "black-hole"];

function canvasState() {
  return document.querySelector<HTMLCanvasElement>(".nvp__space__canvas")?.dataset["state"];
}

module("Space", function (hooks) {
  setupRenderingTest(hooks);

  test("the content is in front of an aria-hidden canvas", async function (assert) {
    await render(
      <template>
        <Space data-test-space><h2>Hello</h2></Space>
      </template>,
    );

    assert.dom("[data-test-space]").hasAttribute("data-scene", "starfield");
    assert.dom("[data-test-space] .nvp__space__content h2").hasText("Hello");
    assert.dom("[data-test-space] canvas").hasAttribute("aria-hidden", "true");
    assert.dom("[data-test-space] canvas").hasStyle({ position: "absolute", zIndex: "-1" });
  });

  for (const scene of SCENES) {
    test(`the ${scene} shader compiles and runs`, async function (assert) {
      const errors: unknown[] = [];
      const original = console.error;

      console.error = (...args: unknown[]) => {
        errors.push(args[0]);
      };

      try {
        await render(
          <template>
            <Space @scene={{scene}} style="height: 100px">Hi</Space>
          </template>,
        );

        await waitUntil(() => canvasState() !== "paused");
      } finally {
        console.error = original;
      }

      assert.deepEqual(errors, [], "no shader errors");
      assert.strictEqual(canvasState(), "running");
    });
  }

  test("the canvas matches the size of the scene", async function (assert) {
    await render(
      <template>
        <Space style="width: 200px; height: 100px">Hi</Space>
      </template>,
    );

    const canvas = document.querySelector<HTMLCanvasElement>(".nvp__space__canvas");

    assert.ok(canvas, "the canvas renders");
    assert.strictEqual(canvas?.clientWidth, 200);
    assert.strictEqual(canvas?.clientHeight, 100);
    assert.ok((canvas?.width ?? 0) >= 100, "the drawing buffer has a size");
  });

  test("a new scene draws with a new shader", async function (assert) {
    const scene = tracked<SpaceScene>("starfield");

    await render(
      <template>
        <Space @scene={{scene.value}} style="height: 100px">Hi</Space>
      </template>,
    );

    await waitUntil(() => canvasState() === "running");
    assert.step(`${canvasState()}`);

    scene.value = "warp";
    await rerender();
    await waitUntil(() => canvasState() === "running");

    assert.step(`${canvasState()}`);
    assert.dom(".nvp__space").hasAttribute("data-scene", "warp");
    assert.verifySteps(["running", "running"]);
  });

  test("a new tilt or speed keeps the running shader", async function (assert) {
    const tilt = tracked(10);
    const speed = tracked(1);
    const proto = WebGLRenderingContext.prototype;
    const original = Object.getOwnPropertyDescriptor(proto, "linkProgram");
    let links = 0;

    Object.defineProperty(proto, "linkProgram", {
      configurable: true,
      value(this: WebGLRenderingContext, program: WebGLProgram) {
        links++;
        (original?.value as typeof proto.linkProgram).call(this, program);
      },
    });

    try {
      await render(
        <template>
          <Space
            @scene="black-hole"
            @tilt={{tilt.value}}
            @speed={{speed.value}}
            style="height: 100px"
          >Hi</Space>
        </template>,
      );

      await waitUntil(() => canvasState() === "running");
      assert.step(`links: ${links}`);

      tilt.value = 45;
      speed.value = 2;
      await rerender();

      assert.step(`links: ${links}`);
      assert.strictEqual(canvasState(), "running");
    } finally {
      if (original) Object.defineProperty(proto, "linkProgram", original);
    }

    assert.verifySteps(["links: 1", "links: 1"]);
  });
});
