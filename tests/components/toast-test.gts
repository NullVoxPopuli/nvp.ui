import { trackedArray } from "@ember/reactive/collections";
import { click, focus, render, triggerKeyEvent, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Toast, Toaster } from "#src/index.ts";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

import type { DismissReason } from "#src/components/toast.gts";

/** Longer than any test, so that the time never ends by itself. */
const LONG = 60_000;

/** Ends the time of every toast. The browser sends the events with a later frame. */
const endTime = () => {
  for (const animation of document.getAnimations()) animation.finish();
};

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
const playState = () =>
  getComputedStyle(document.querySelector(".nvp__toast") as Element).animationPlayState;
const playStates = () =>
  Array.from(
    document.querySelectorAll(".nvp__toast"),
    (toast) => getComputedStyle(toast).animationPlayState,
  );

module("Toast", function (hooks) {
  setupRenderingTest(hooks);

  test("the toaster is a named region in the top layer, with a polite list", async function (assert) {
    await render(<template><Toaster /></template>);

    assert.dom("section.nvp__toaster").hasAttribute("aria-label", "Notifications");
    assert.dom(".nvp__toaster").hasAttribute("data-position", "bottom-end");
    assert.true(
      document.querySelector(".nvp__toaster")?.matches(":popover-open"),
      "the region is an open popover",
    );
    assert.dom("ol.nvp__toaster__list").hasAttribute("aria-live", "polite");
  });

  test("a toast calls @onDismiss after @duration", async function (assert) {
    const toasts = trackedArray(["Saved"]);
    const dismiss = (message: string, reason: DismissReason) => {
      assert.step(`${message} ${reason}`);
      toasts.splice(toasts.indexOf(message), 1);
    };

    await render(
      <template>
        <Toaster>
          {{#each toasts as |message|}}
            <Toast @duration={{20}} @onDismiss={{fn dismiss message}}>{{message}}</Toast>
          {{/each}}
        </Toaster>
      </template>,
    );

    assert.dom("li.nvp__toast").hasText("Saved");

    await waitUntil(() => !document.querySelector(".nvp__toast"));

    assert.verifySteps(["Saved timeout"]);
  });

  test("the dismiss button and Escape dismiss the toast", async function (assert) {
    const dismiss = (reason: DismissReason) => assert.step(reason);

    await render(
      <template>
        <Toaster>
          <Toast @duration={{Infinity}} @dismissLabel="Close" @onDismiss={{dismiss}}>Copied</Toast>
        </Toaster>
      </template>,
    );

    assert.dom(".nvp__toast button").hasAttribute("aria-label", "Close");
    assert.strictEqual(
      getComputedStyle(document.querySelector(".nvp__toast") as Element).animationName,
      "none",
      "an infinite toast has no timer",
    );

    await click(".nvp__toast button");
    assert.verifySteps(["dismiss"]);

    await triggerKeyEvent(".nvp__toast button", "keydown", "Escape");
    assert.verifySteps(["dismiss"]);
  });

  test("the focus in a toast stops the time of every toast, also those behind it", async function (assert) {
    const toasts = trackedArray(["Saved", "Saved", "Copied"]);
    /**
     * The timers end together, in no set order.
     */
    let count = 0;
    const dismiss = (reason: DismissReason) => {
      count++;
      assert.step(reason);
    };

    await render(
      <template>
        <Toaster>
          {{#each toasts as |message|}}
            <Toast @duration={{LONG}} @onDismiss={{dismiss}}>{{message}}</Toast>
          {{/each}}
        </Toaster>
        <button type="button" class="outside">Outside</button>
      </template>,
    );

    await focus(".nvp__toast:not([inert]) button");

    assert.deepEqual(playStates(), ["paused", "paused", "paused"]);

    await wait(60);
    assert.verifySteps([], "no timeout while the focus is in the list");

    await focus(".outside");
    assert.deepEqual(playStates(), ["running", "running", "running"]);

    endTime();
    await waitUntil(() => count === 3);
    assert.verifySteps(["timeout", "timeout", "timeout"]);
  });

  test("the focus in the toast stops the time", async function (assert) {
    let count = 0;
    const dismiss = (reason: DismissReason) => {
      count++;
      assert.step(reason);
    };

    await render(
      <template>
        <Toaster>
          <Toast @duration={{LONG}} @onDismiss={{dismiss}}>Saved</Toast>
        </Toaster>
        <button type="button" class="outside">Outside</button>
      </template>,
    );

    await focus(".nvp__toast button");
    assert.strictEqual(playState(), "paused");

    await wait(60);
    assert.verifySteps([], "no timeout while the focus is in the toast");

    await focus(".outside");
    assert.strictEqual(playState(), "running");

    endTime();
    await waitUntil(() => count === 1);
    assert.verifySteps(["timeout"]);
  });

  test("after a dismiss, the focus goes to the next toast, and then back to the page", async function (assert) {
    const toasts = trackedArray(["Saved", "Copied", "Sent"]);
    const dismiss = (message: string) => {
      toasts.splice(toasts.indexOf(message), 1);
    };

    await render(
      <template>
        <button type="button" class="before">Before</button>
        <Toaster>
          {{#each toasts as |message|}}
            <Toast @duration={{Infinity}} @onDismiss={{fn dismiss message}}>{{message}}</Toast>
          {{/each}}
        </Toaster>
      </template>,
    );

    const dismissOf = (message: string) =>
      Array.from(document.querySelectorAll(".nvp__toast"))
        .find((toast) => toast.textContent?.includes(message))
        ?.querySelector("button") ?? null;

    await focus(".before");
    await focus(dismissOf("Copied") as HTMLElement);
    await click(dismissOf("Copied") as HTMLElement);

    assert.dom(dismissOf("Sent")).isFocused("the next toast");

    await triggerKeyEvent(dismissOf("Sent") as HTMLElement, "keydown", "Escape");

    assert.dom(dismissOf("Saved")).isFocused("the toast before, when there is no next toast");

    await click(dismissOf("Saved") as HTMLElement);

    assert.dom(".nvp__toast").doesNotExist();
    assert.dom(".before").isFocused("the element that had the focus before the toaster");
  });

  test("a dismiss from outside the toast leaves the focus alone", async function (assert) {
    const toasts = trackedArray(["Saved", "Copied"]);
    const dismiss = (message: string) => {
      toasts.splice(toasts.indexOf(message), 1);
    };

    await render(
      <template>
        <button type="button" class="outside">Outside</button>
        <Toaster>
          {{#each toasts as |message|}}
            <Toast @duration={{Infinity}} @onDismiss={{fn dismiss message}}>{{message}}</Toast>
          {{/each}}
        </Toaster>
      </template>,
    );

    await focus(".outside");
    await triggerKeyEvent(".nvp__toast button", "keydown", "Escape");

    assert.dom(".nvp__toast").exists({ count: 1 });
    assert.dom(".outside").isFocused();
  });

  test("@variant and @position", async function (assert) {
    const dismiss = () => {};

    await render(
      <template>
        <Toaster @position="top-start" @label="Alerts">
          <Toast @variant="success" @onDismiss={{dismiss}}>Saved</Toast>
          <Toast @onDismiss={{dismiss}}>Working</Toast>
        </Toaster>
      </template>,
    );

    assert.dom(".nvp__toaster").hasAttribute("data-position", "top-start");
    assert.dom(".nvp__toaster").hasAttribute("aria-label", "Alerts");
    assert.dom(".nvp__toast:nth-child(1)").hasAttribute("data-variant", "success");
    assert.dom(".nvp__toast:nth-child(2)").hasAttribute("data-variant", "info");
  });

  test("toasts with the same variant and message become one stack", async function (assert) {
    const toasts = trackedArray([
      { text: "Copied", variant: "info" as const },
      { text: "Saved", variant: "success" as const },
      { text: "Copied", variant: "info" as const },
      { text: "Copied", variant: "success" as const },
      { text: "Copied", variant: "info" as const },
    ]);
    const noop = () => {};

    await render(
      <template>
        <Toaster>
          {{#each toasts as |toast|}}
            <Toast @variant={{toast.variant}} @duration={{Infinity}} @onDismiss={{noop}}>
              {{toast.text}}
            </Toast>
          {{/each}}
        </Toaster>
      </template>,
    );

    const all = () => Array.from(document.querySelectorAll<HTMLElement>(".nvp__toast"));
    const rows = () => all().map((toast) => toast.style.getPropertyValue("--toast-row"));

    assert.deepEqual(
      rows(),
      ["3", "1", "3", "2", "3"],
      "the stack is at the place of its newest toast",
    );
    assert.deepEqual(
      all().map((toast) => toast.hasAttribute("data-stacked")),
      [true, false, true, false, false],
    );
    assert.deepEqual(
      all().map((toast) => toast.inert),
      [true, false, true, false, false],
      "only the front toast takes the focus",
    );
    assert.dom(all()[4]).hasAttribute("data-stack-count", "3");
    assert.dom(all()[1]).doesNotHaveAttribute("data-stack-count");
    assert
      .dom(all()[3])
      .doesNotHaveAttribute("data-stack-count", "another variant is not in the stack");

    toasts.splice(4, 1);
    await waitUntil(() => all().length === 4);
    await wait(0);

    assert.dom(all()[2]).hasAttribute("data-stack-count", "2");
    assert.dom(all()[2]).doesNotHaveAttribute("data-stacked", "the next toast comes to the front");
    assert.false(all()[2]?.inert);

    toasts.splice(2, 1);
    await waitUntil(() => all().length === 3);
    await wait(0);

    assert.dom(".nvp__toast[data-stack-count]").doesNotExist("one toast is not a stack");
    assert.dom(".nvp__toast[data-stacked]").doesNotExist();
  });

  module("with forced states", function (hooks) {
    setupForcedStates(hooks);

    test("the pointer on the list stops the time of every toast, also those behind", async function (assert) {
      let count = 0;
      const dismiss = (reason: DismissReason) => {
        count++;
        assert.step(reason);
      };

      await render(
        <template>
          <Toaster>
            <Toast @duration={{LONG}} @onDismiss={{dismiss}}>Saved</Toast>
            <Toast @duration={{LONG}} @onDismiss={{dismiss}}>Saved</Toast>
          </Toaster>
        </template>,
      );

      assert.dom(".nvp__toast[inert]").exists({ count: 1 }, "one toast is behind the other");

      /**
       * The pointer on any toast puts the list in `:hover`, as its ancestor.
       */
      const list = document.querySelector(".nvp__toaster__list") as HTMLElement;

      forceState(list, "hover");
      assert.deepEqual(playStates(), ["paused", "paused"]);

      await wait(60);
      assert.verifySteps([], "no timeout while the pointer is on the list");

      list.removeAttribute("data-force-hover");
      assert.deepEqual(playStates(), ["running", "running"]);

      endTime();
      await waitUntil(() => count === 2);
      assert.verifySteps(["timeout", "timeout"]);
    });
  });
});
