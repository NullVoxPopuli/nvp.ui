import { fn } from "@ember/helper";
import { trackedArray } from "@ember/reactive/collections";
import {
  click,
  focus,
  render,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Toast, Toaster } from "#src/index.ts";

import type { DismissReason } from "#src/components/toast.gts";

const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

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

    await click(".nvp__toast button");
    assert.verifySteps(["dismiss"]);

    await triggerKeyEvent(".nvp__toast button", "keydown", "Escape");
    assert.verifySteps(["dismiss"]);
  });

  test("the pointer on the toast stops the time", async function (assert) {
    const dismiss = (reason: DismissReason) => assert.step(reason);

    await render(
      <template>
        <Toaster>
          <Toast @duration={{30}} @onDismiss={{dismiss}}>Saved</Toast>
        </Toaster>
      </template>,
    );

    await triggerEvent(".nvp__toast", "pointerenter");
    assert.dom(".nvp__toast").hasAttribute("data-paused");

    await wait(60);
    assert.verifySteps([], "no timeout while the pointer is on the toast");

    await triggerEvent(".nvp__toast", "pointerleave");
    assert.dom(".nvp__toast").doesNotHaveAttribute("data-paused");

    await wait(60);
    assert.verifySteps(["timeout"]);
  });

  test("the focus in the toast stops the time", async function (assert) {
    const dismiss = (reason: DismissReason) => assert.step(reason);

    await render(
      <template>
        <Toaster>
          <Toast @duration={{30}} @onDismiss={{dismiss}}>Saved</Toast>
        </Toaster>
        <button type="button" class="outside">Outside</button>
      </template>,
    );

    await focus(".nvp__toast button");
    assert.dom(".nvp__toast").hasAttribute("data-paused");

    await wait(60);
    assert.verifySteps([], "no timeout while the focus is in the toast");

    await focus(".outside");
    assert.dom(".nvp__toast").doesNotHaveAttribute("data-paused");

    await wait(60);
    assert.verifySteps(["timeout"]);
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
});
