import { tracked } from "@glimmer/tracking";
import { render, rerender, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Loading } from "#src/index.ts";

function canvasState() {
  return document.querySelector<HTMLCanvasElement>(".nvp__loading__canvas")?.dataset["state"];
}

module("Loading", function (hooks) {
  setupRenderingTest(hooks);

  test("it is a status with a hidden label", async function (assert) {
    await render(<template><Loading data-test-loading /></template>);

    assert.dom("[data-test-loading]").hasAttribute("role", "status");
    assert.dom("[data-test-loading]").hasText("Loading");
    assert.dom("[data-test-loading] canvas").hasAttribute("aria-hidden", "true");
    assert.dom("[data-test-loading] .nvp__loading__label").hasStyle({ position: "absolute" });
  });

  test("@label changes the text", async function (assert) {
    await render(<template><Loading @label="Saving" /></template>);

    assert.dom("[role=status]").hasText("Saving");
  });

  test("the shader compiles and runs", async function (assert) {
    const errors: unknown[] = [];
    const original = console.error;

    console.error = (...args: unknown[]) => {
      errors.push(args[0]);
    };

    try {
      await render(<template><Loading /></template>);
      await waitUntil(() => canvasState() !== undefined && canvasState() !== "paused");
    } finally {
      console.error = original;
    }

    assert.deepEqual(errors, [], "no shader errors");
    assert.strictEqual(canvasState(), "running");
  });

  test("the CSS ring shows only until the shader runs", async function (assert) {
    await render(<template><Loading /></template>);
    await waitUntil(() => canvasState() === "running");

    const loading = document.querySelector(".nvp__loading");
    const canvas = document.querySelector<HTMLCanvasElement>(".nvp__loading__canvas");

    if (!loading || !canvas) throw new Error("the indicator did not render");

    assert.strictEqual(getComputedStyle(loading, "::before").display, "none");

    canvas.dataset["state"] = "unsupported";

    assert.strictEqual(getComputedStyle(loading, "::before").display, "block");
  });

  test("--loading-size sets the size of the canvas", async function (assert) {
    await render(<template><Loading style="--loading-size: 64px" /></template>);

    const canvas = document.querySelector<HTMLCanvasElement>(".nvp__loading__canvas");

    assert.strictEqual(canvas?.clientWidth, 64);
    assert.strictEqual(canvas?.clientHeight, 64);
  });

  test("@progress makes a progressbar", async function (assert) {
    const progress = tracked(25);

    await render(
      <template>
        <Loading @progress={{progress.value}} @label="Upload" data-test-loading />
      </template>,
    );

    assert.dom("[data-test-loading]").hasAttribute("role", "progressbar");
    assert.dom("[data-test-loading]").hasAria("label", "Upload");
    assert.dom("[data-test-loading]").hasAria("valuemin", "0");
    assert.dom("[data-test-loading]").hasAria("valuemax", "100");
    assert.dom("[data-test-loading]").hasAria("valuenow", "25");
    assert.dom("[data-test-loading] .nvp__loading__label").doesNotExist();

    progress.value = 140;
    await rerender();

    assert.dom("[data-test-loading]").hasAria("valuenow", "100");
  });

  test("the CSS ring shows the progress without WebGL", async function (assert) {
    await render(<template><Loading @progress={{50}} /></template>);
    await waitUntil(() => canvasState() === "running");

    const loading = document.querySelector<HTMLElement>(".nvp__loading");
    const canvas = document.querySelector<HTMLCanvasElement>(".nvp__loading__canvas");

    if (!loading || !canvas) throw new Error("the indicator did not render");

    canvas.dataset["state"] = "unsupported";

    const before = getComputedStyle(loading, "::before");

    assert.strictEqual(loading.style.getPropertyValue("--loading-progress"), "0.5");
    assert.strictEqual(before.animationName, "none");
    assert.true(before.backgroundImage.startsWith("conic-gradient"), "the arc is a conic gradient");
  });

  test("a new progress keeps the running shader", async function (assert) {
    const progress = tracked<number | undefined>(undefined);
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
      await render(<template><Loading @progress={{progress.value}} /></template>);
      await waitUntil(() => canvasState() === "running");
      assert.step(`status links: ${links}`);

      progress.value = 30;
      await rerender();
      progress.value = 60;
      await rerender();

      assert.step(`progressbar links: ${links}`);
      assert.strictEqual(canvasState(), "running");
    } finally {
      if (original) Object.defineProperty(proto, "linkProgram", original);
    }

    assert.verifySteps(["status links: 1", "progressbar links: 1"]);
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
      await render(<template><Loading @speed={{speed.value}} /></template>);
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

  test("a removed Loading gives its WebGL context back", async function (assert) {
    const shown = tracked(true);

    await render(
      <template>
        {{#if shown.value}}
          <Loading />
        {{/if}}
      </template>,
    );

    await waitUntil(() => canvasState() === "running");

    const gl = document
      .querySelector<HTMLCanvasElement>(".nvp__loading__canvas")
      ?.getContext("webgl");

    assert.false(gl?.isContextLost());

    shown.value = false;
    await rerender();

    assert.true(gl?.isContextLost(), "the browser can reuse the context");
  });

  test("the ring draws again when a lost context comes back", async function (assert) {
    await render(<template><Loading /></template>);
    await waitUntil(() => canvasState() === "running");

    const gl = document
      .querySelector<HTMLCanvasElement>(".nvp__loading__canvas")
      ?.getContext("webgl");
    const lose = gl?.getExtension("WEBGL_lose_context");

    lose?.loseContext();
    await waitUntil(() => canvasState() === "unsupported");
    assert.step(`${canvasState()}`);

    lose?.restoreContext();
    await waitUntil(() => canvasState() === "running");
    assert.step(`${canvasState()}`);

    assert.verifySteps(["unsupported", "running"]);
  });
});
