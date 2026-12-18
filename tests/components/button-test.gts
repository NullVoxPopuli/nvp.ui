import { trackedObject } from "@ember/reactive/collections";
import {
  click,
  find,
  focus,
  render,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button } from "#src/index.ts";

module("Button", function (hooks) {
  setupRenderingTest(hooks);

  test("calls @onClick when clicked", async function (assert) {
    const handleClick = () => assert.step("clicked");

    await render(
      <template>
        <Button @onClick={{handleClick}}>Click me</Button>
      </template>,
    );

    assert.dom(".nvp__button").hasText("Click me");

    await click(".nvp__button");

    assert.verifySteps(["clicked"]);
  });

  test("does not call @onClick when disabled", async function (assert) {
    const handleClick = () => assert.step("clicked");

    await render(
      <template>
        <Button @disabled="Reason for being disabled" @onClick={{handleClick}}>
          Click me
        </Button>
      </template>,
    );

    assert.dom(".nvp__button").hasAttribute("aria-disabled");

    await click(".nvp__button");

    assert.verifySteps([]);
  });

  test("can be clicked without an @onClick", async function (assert) {
    await render(
      <template>
        <Button>Click me</Button>
      </template>,
    );

    await click(".nvp__button");

    assert.dom(".nvp__button").hasText("Click me");
  });

  test("splatted attributes land on the underlying button", async function (assert) {
    await render(
      <template>
        <Button aria-pressed="true" data-test-mute>Mute</Button>
      </template>,
    );

    assert.dom(".nvp__button").hasAttribute("aria-pressed", "true");
    assert.dom(".nvp__button").hasAttribute("data-test-mute");
  });

  test("without splatted attributes, none are present", async function (assert) {
    await render(
      <template>
        <Button>Click me</Button>
      </template>,
    );

    assert.dom(".nvp__button").doesNotHaveAttribute("aria-pressed");
  });

  test("splatted class merges with the component's own class", async function (assert) {
    await render(
      <template>
        <Button class="custom-class">Click me</Button>
      </template>,
    );

    assert.dom(".nvp__button").hasClass("nvp__button");
    assert.dom(".nvp__button").hasClass("custom-class");
  });

  test("splatted attributes update reactively", async function (assert) {
    const state = trackedObject({ pressed: false });
    const toggle = () => (state.pressed = !state.pressed);

    await render(
      <template>
        <Button aria-pressed="{{if state.pressed 'true' 'false'}}" @onClick={{toggle}}>
          Mute
        </Button>
      </template>,
    );

    assert.dom(".nvp__button").hasAttribute("aria-pressed", "false");

    await click(".nvp__button");

    assert.dom(".nvp__button").hasAttribute("aria-pressed", "true");

    await click(".nvp__button");

    assert.dom(".nvp__button").hasAttribute("aria-pressed", "false");
  });

  test("{{on 'click'}} via splattributes fires", async function (assert) {
    const handleClick = () => assert.step("clicked");

    await render(
      <template>
        <Button {{on "click" handleClick}}>Click me</Button>
      </template>,
    );

    await click(".nvp__button");

    assert.verifySteps(["clicked"]);
  });

  test("a disabled toggle still shows its reason and does not call @onClick", async function (assert) {
    const handleClick = () => assert.step("clicked");

    await render(
      <template>
        <Button aria-pressed="true" @disabled="Reason for being disabled" @onClick={{handleClick}}>
          Mute
        </Button>
      </template>,
    );

    assert.dom(".nvp__button").hasAttribute("aria-pressed", "true");
    assert.dom(".nvp__button").hasAttribute("aria-disabled");
    assert.dom(".nvp__button__disabled-reason").hasText("Reason for being disabled");

    await click(".nvp__button");

    assert.verifySteps([]);
  });

  test("{{on 'click'}} via splattributes is NOT suppressed by @disabled", async function (assert) {
    // Unlike @onClick, event listeners attached via splattributes bind
    // directly to the element, so the component cannot intercept them.
    // The button uses aria-disabled (not the disabled attribute) so that
    // the "why disabled" popover stays focusable, which means the browser
    // does not suppress these events either.
    //
    // This test documents that tradeoff: use @onClick when the action
    // should be suppressed while disabled.
    const handleClick = () => assert.step("clicked");

    await render(
      <template>
        <Button @disabled="Reason for being disabled" {{on "click" handleClick}}>
          Click me
        </Button>
      </template>,
    );

    await click(".nvp__button");

    assert.verifySteps(["clicked"]);
  });

  test("@tooltip describes the button, and is not part of its name", async function (assert) {
    await render(
      <template>
        <Button aria-label="Mirror" @tooltip="Mirror the video (H)">🪞</Button>
      </template>,
    );

    const tooltip = document.querySelector(".nvp__button__tooltip");

    assert.dom(tooltip).hasText("Mirror the video (H)");
    assert.dom(tooltip).hasAttribute("role", "tooltip");
    assert.dom(tooltip).hasAria("hidden", "true");
    assert.dom(".nvp__button").hasAria("describedby", tooltip?.id ?? "no id");
    assert.dom(tooltip).doesNotHaveAttribute("tabindex", "the focus on the button shows it");
  });

  test("@tooltip shows on keyboard focus", async function (assert) {
    await render(
      <template>
        <Button @tooltip="A hint">Click me</Button>
      </template>,
    );

    assert.dom(".nvp__button__tooltip").hasStyle({ opacity: "0" });

    /**
     * With no pointer use before it, Chrome gives a `focus()` `:focus-visible`, as for a key.
     */
    await focus(".nvp__button");
    await waitUntil(() => {
      const tooltip = document.querySelector(".nvp__button__tooltip");

      return tooltip && getComputedStyle(tooltip).opacity === "1";
    });

    assert.dom(".nvp__button__tooltip").hasStyle({ pointerEvents: "all", transitionDelay: "0s" });
  });

  test("@tooltip waits --tooltip-delay on hover, and hides at once", async function (assert) {
    await render(
      <template>
        <Button @tooltip="A hint">Click me</Button>
      </template>,
    );

    /**
     * The build can write `300ms` as `.3s`.
     */
    const delay = getComputedStyle(document.querySelector(".nvp__button") as Element)
      .getPropertyValue("--tooltip-delay")
      .trim();
    const ms = delay.endsWith("ms") ? Number.parseFloat(delay) : Number.parseFloat(delay) * 1000;

    assert.strictEqual(ms, 300);
    assert.dom(".nvp__button__tooltip").hasStyle({ transitionDelay: "0s" }, "it hides at once");
  });

  test("Escape hides the hints until the focus or pointer leaves", async function (assert) {
    await render(
      <template>
        <Button @tooltip="A hint">Click me</Button>
      </template>,
    );

    await focus(".nvp__button");
    await triggerKeyEvent(".nvp__button", "keydown", "Escape");

    assert.dom(".nvp__button").hasAttribute("data-hints-dismissed");

    /**
     * On a slow runner, the tooltip can start to fade in before the Escape,
     * and then the fade out is still running here.
     */
    for (const animation of document.getAnimations()) animation.finish();

    assert.dom(".nvp__button__tooltip").hasStyle({ opacity: "0", pointerEvents: "none" });

    await triggerEvent(".nvp__button", "pointerleave");

    assert.dom(".nvp__button").doesNotHaveAttribute("data-hints-dismissed");
  });

  test("while disabled, the reason shows instead of @tooltip", async function (assert) {
    await render(
      <template>
        <Button @tooltip="A hint" @disabled="Not now">Click me</Button>
      </template>,
    );

    assert.dom(".nvp__button__tooltip").doesNotExist();
    assert.dom(".nvp__button__disabled-reason").hasText("Not now");
    assert.dom(".nvp__button").doesNotHaveAttribute("aria-describedby");
  });

  test("an icon alone is centered, and the button is as tall as a text button", async function (assert) {
    await render(
      <template>
        <Button aria-label="Open" data-icon>
          <svg width="1em" height="1em" viewBox="0 0 24 24" aria-hidden="true">
            <rect width="24" height="24" />
          </svg>
        </Button>
        <Button data-text>Open</Button>
      </template>,
    );

    const button = find("[data-icon]")?.getBoundingClientRect();
    const icon = find("[data-icon] svg")?.getBoundingClientRect();
    const text = find("[data-text]")?.getBoundingClientRect();

    if (!button || !icon || !text) throw new Error("Nothing rendered");

    const above = icon.top - button.top;
    const below = button.bottom - icon.bottom;

    assert.true(Math.abs(above - below) < 1, `${above}px above the icon, ${below}px below it`);
    assert.strictEqual(button.height, text.height);
  });

  test("@tooltip can be a component", async function (assert) {
    const Hint = <template>
      Press <kbd>H</kbd>
    </template>;

    await render(
      <template>
        <Button @tooltip={{Hint}}>Click me</Button>
      </template>,
    );

    assert.dom(".nvp__button__tooltip kbd").hasText("H");
  });

  test("a splatted aria-describedby wins over @tooltip", async function (assert) {
    await render(
      <template>
        <Button @tooltip="A hint" aria-describedby="elsewhere">Click me</Button>
      </template>,
    );

    assert.dom(".nvp__button").hasAria("describedby", "elsewhere");
  });
});
