import { tracked } from "@glimmer/tracking";
import { render, rerender, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Space } from "#src/index.ts";

import type { SpaceScene } from "#src/index.ts";

const SCENES: SpaceScene[] = ["starfield", "nebula"];

function canvasState() {
  return document.querySelector<HTMLCanvasElement>(".nvp__space__canvas")?.dataset["state"];
}

/**
 * The same context the component draws with,
 * because a canvas has only one `webgl` context.
 */
function contextOf(selector: string) {
  const gl = document.querySelector<HTMLCanvasElement>(selector)?.getContext("webgl");

  if (!gl) throw new Error(`No WebGL context on ${selector}`);

  return gl;
}

function loseContextOf(gl: WebGLRenderingContext) {
  const extension = gl.getExtension("WEBGL_lose_context");

  if (!extension) throw new Error("No WEBGL_lose_context");

  return extension;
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

    scene.value = "nebula";
    await rerender();
    await waitUntil(() => canvasState() === "running");

    assert.step(`${canvasState()}`);
    assert.dom(".nvp__space").hasAttribute("data-scene", "nebula");
    assert.verifySteps(["running", "running"]);
  });

  test("a new speed keeps the running shader", async function (assert) {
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
          <Space @scene="nebula" @speed={{speed.value}} style="height: 100px">Hi</Space>
        </template>,
      );

      await waitUntil(() => canvasState() === "running");
      assert.step(`links: ${links}`);

      speed.value = 2;
      await rerender();

      assert.step(`links: ${links}`);
      assert.strictEqual(canvasState(), "running");
    } finally {
      if (original) Object.defineProperty(proto, "linkProgram", original);
    }

    assert.verifySteps(["links: 1", "links: 1"]);
  });

  test("a removed scene gives its WebGL context back", async function (assert) {
    const shown = tracked(true);

    await render(
      <template>
        {{#if shown.value}}
          <Space style="height: 100px">Hi</Space>
        {{/if}}
      </template>,
    );

    await waitUntil(() => canvasState() === "running");

    const gl = contextOf(".nvp__space__canvas");

    assert.false(gl.isContextLost());

    shown.value = false;
    await rerender();

    assert.true(gl.isContextLost(), "the browser can reuse the context");
  });

  test("a new scene keeps the WebGL context", async function (assert) {
    const scene = tracked<SpaceScene>("starfield");

    await render(
      <template>
        <Space @scene={{scene.value}} style="height: 100px">Hi</Space>
      </template>,
    );

    await waitUntil(() => canvasState() === "running");

    const gl = contextOf(".nvp__space__canvas");

    scene.value = "nebula";
    await rerender();
    await waitUntil(() => canvasState() === "running");

    assert.false(gl.isContextLost());
  });

  test("the scene draws again when a lost context comes back", async function (assert) {
    await render(
      <template>
        <Space style="height: 100px">Hi</Space>
      </template>,
    );

    await waitUntil(() => canvasState() === "running");

    const lose = loseContextOf(contextOf(".nvp__space__canvas"));

    lose.loseContext();
    await waitUntil(() => canvasState() === "unsupported");
    assert.step(`${canvasState()}`);

    lose.restoreContext();
    await waitUntil(() => canvasState() === "running");
    assert.step(`${canvasState()}`);

    assert.verifySteps(["unsupported", "running"]);
  });
});
