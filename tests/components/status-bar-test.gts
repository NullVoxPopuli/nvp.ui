import { trackedObject } from "@ember/reactive/collections";
import { click, render, rerender, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { StatusBar } from "#src/index.ts";

module("StatusBar", function (hooks) {
  setupRenderingTest(hooks);

  test("an info message is in the status live region", async function (assert) {
    await render(
      <template>
        <StatusBar>Compiling</StatusBar>
      </template>,
    );

    assert.dom(".nvp__status-bar").hasAttribute("data-variant", "info");
    assert.dom("[role=status]").hasText("Compiling");
    assert.dom("[role=alert]").hasText("", "the alert region is on the page, empty");
    assert.dom(".nvp__status-bar button").doesNotExist("no dismiss button without @onDismiss");
  });

  test("each variant", async function (assert) {
    const state = trackedObject({
      variant: "progress" as "info" | "progress" | "success" | "error",
    });

    await render(
      <template>
        <StatusBar @variant={{state.variant}}>Message</StatusBar>
      </template>,
    );

    assert.dom(".nvp__status-bar").hasAttribute("data-variant", "progress");
    assert.dom("[role=status]").hasText("Message");

    state.variant = "success";
    await rerender();

    assert.dom(".nvp__status-bar").hasAttribute("data-variant", "success");
    assert.dom("[role=status]").hasText("Message");

    state.variant = "error";
    await rerender();

    assert.dom(".nvp__status-bar").hasAttribute("data-variant", "error");
    assert.dom("[role=alert]").hasText("Message", "an error moves into the alert region");
    assert.dom("[role=status]").hasText("");
  });

  test("the dismiss button calls @onDismiss", async function (assert) {
    const state = trackedObject<{ error: string | undefined }>({ error: "Unexpected token" });
    const dismiss = () => {
      assert.step("dismiss");
      state.error = undefined;
    };

    await render(
      <template>
        <StatusBar @variant="error" @onDismiss={{dismiss}} @dismissLabel="Dismiss the error">
          {{state.error}}
        </StatusBar>
      </template>,
    );

    assert.dom("[role=alert]").hasText("Unexpected token");
    assert.dom("button").hasAttribute("aria-label", "Dismiss the error");
    assert.dom("button").hasAttribute("type", "button");

    await click("button");

    assert.verifySteps(["dismiss"]);
    assert.dom("[role=alert]").hasText("", "the caller removed the message");
  });

  test("the dismiss button does not make the bar taller", async function (assert) {
    const noop = () => {};

    await render(
      <template>
        <StatusBar id="plain" @variant="info">Compiled</StatusBar>
        <StatusBar id="dismissable" @variant="error" @onDismiss={{noop}}>Failed</StatusBar>
      </template>,
    );

    const height = (id: string) => document.getElementById(id)?.getBoundingClientRect().height;

    assert.strictEqual(height("dismissable"), height("plain"));
  });

  test("@fadeAfter fades the bar, and new content shows it again", async function (assert) {
    const state = trackedObject({ message: "Compiling" });

    await render(
      <template>
        <StatusBar @variant="progress" @fadeAfter={{20}}>{{state.message}}</StatusBar>
      </template>,
    );

    assert.dom(".nvp__status-bar").doesNotHaveAttribute("data-faded");

    await waitUntil(() => document.querySelector(".nvp__status-bar[data-faded]"));
    assert.dom(".nvp__status-bar").hasAttribute("data-faded");
    assert.dom("[role=status]").hasText("Compiling", "the faded bar keeps its live region");

    state.message = "Rendering";
    await rerender();

    assert.dom(".nvp__status-bar").doesNotHaveAttribute("data-faded");

    await waitUntil(() => document.querySelector(".nvp__status-bar[data-faded]"));
    assert.dom("[role=status]").hasText("Rendering");
  });

  test("an error does not fade", async function (assert) {
    await render(
      <template>
        <StatusBar @variant="error" @fadeAfter={{1}}>Broken</StatusBar>
      </template>,
    );

    await new Promise((resolve) => setTimeout(resolve, 20));

    assert.dom(".nvp__status-bar").doesNotHaveAttribute("data-faded");
  });

  test("attributes go to the bar", async function (assert) {
    await render(
      <template>
        <StatusBar data-test-status>Ready</StatusBar>
      </template>,
    );

    assert.dom(".nvp__status-bar").hasAttribute("data-test-status");
  });
});
