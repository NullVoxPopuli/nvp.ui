import {
  blur,
  click,
  find,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { InlineConfirmButton } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

const TRIGGER = ".nvp__inline-confirm-button__trigger";
const GROUP = ".nvp__inline-confirm-button__confirm";
const CONFIRM = "[data-confirm]";
const CANCEL = "[data-cancel]";
const ECHO = "[data-echo]";
const TAB = ".nvp__inline-confirm-button__tab";
const HINT = ".nvp__inline-confirm-button__kbd-hints";

/**
 * The slide of the confirm step and its buttons, and not the CSS transitions.
 */
function slideOf(group: Element | null) {
  return (group?.getAnimations({ subtree: true }) ?? []).filter(
    (animation) => !(animation instanceof CSSTransition || animation instanceof CSSAnimation),
  );
}

/**
 * In CSS pixels, as the keyframes are. The test container is scaled.
 */
function widthOf(element: Element | null) {
  return element ? parseFloat(getComputedStyle(element).width) : 0;
}

function deferred() {
  let resolve!: () => void;
  let reject!: (reason: unknown) => void;
  const promise = new Promise<void>((res, rej) => {
    resolve = res;
    reject = rej;
  });

  return { promise, resolve, reject };
}

module("InlineConfirmButton", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  test("the first click asks, and the confirm button runs @onConfirm", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @confirmLabel="Delete" @onConfirm={{remove}}>Delete file</InlineConfirmButton>
      </template>,
    );

    assert.dom(TRIGGER).hasText("Delete file");
    assert.dom(GROUP).doesNotExist();

    await click(TRIGGER);

    assert.verifySteps([]);
    assert.dom(GROUP).hasAttribute("role", "group");
    assert.dom(ECHO).hasText("Delete file", "the copy keeps the text of the button");
    assert.dom(ECHO).hasAttribute("inert");
    assert.dom(ECHO).hasAttribute("aria-hidden", "true");
    assert.dom(GROUP).hasAttribute("aria-labelledby", find(ECHO)?.id ?? "");
    assert.dom(TAB).hasText("confirm:");
    assert.dom(CONFIRM).hasText("Delete");
    assert.dom(CONFIRM).hasAttribute("data-variant", "danger");
    assert.dom(CANCEL).hasText("Cancel");

    await click(CONFIRM);

    assert.verifySteps(["confirmed"]);
    assert.dom(GROUP).hasAttribute("data-succeeded");
    assert.dom(TAB).hasText("Done");

    /**
     * The success message stays for a second.
     */
    await waitUntil(() => !find(GROUP), { timeout: 3000 });
    await settled();

    assert.dom(TRIGGER).isFocused();
  });

  test("the confirm button is the farthest from the copy, on both sides", async function (assert) {
    const clear = () => assert.step("confirmed");

    await render(
      <template>
        <div style="display: flex; justify-content: space-between; width: 40rem">
          <InlineConfirmButton id="first" @onConfirm={{clear}}>Clear</InlineConfirmButton>
          <InlineConfirmButton id="last" @onConfirm={{clear}}>Clear</InlineConfirmButton>
        </div>
      </template>,
    );

    /**
     * The names of the buttons, from left to right on the screen.
     */
    const onScreen = (scope: string) => {
      /**
       * The buttons slide out from under the copy. The end positions matter here.
       */
      for (const animation of document.getAnimations()) animation.finish();

      return Object.entries({ copy: ECHO, cancel: CANCEL, confirm: CONFIRM })
        .map(([name, selector]) => ({
          name,
          left: find(`${scope} ${selector}`)?.getBoundingClientRect().left ?? 0,
        }))
        .sort((a, b) => a.left - b.left)
        .map(({ name }) => name);
    };

    const first = ".nvp__inline-confirm-button:has(#first)";
    const last = ".nvp__inline-confirm-button:has(#last)";

    await click("#first");

    assert.dom(`${first} ${GROUP}`).hasAttribute("data-side", "start");
    assert.deepEqual(onScreen(first), ["copy", "cancel", "confirm"]);

    await triggerKeyEvent(CANCEL, "keydown", "Escape");
    await click("#last");

    assert.dom(`${last} ${GROUP}`).hasAttribute("data-side", "end");
    assert.deepEqual(onScreen(last), ["confirm", "cancel", "copy"]);
    assert.verifySteps([]);
  });

  test("cancel during the success message goes back at once", async function (assert) {
    const clear = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @successLabel="Cleared" @onConfirm={{clear}}>Clear all</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);
    await click(CONFIRM);

    assert.dom(TAB).hasText("Cleared");
    assert.dom(CONFIRM).hasAttribute("aria-disabled", "true", "a second confirm does nothing");
    assert.dom(CANCEL).doesNotHaveAttribute("aria-disabled");

    await click(CONFIRM);
    await click(CANCEL);

    assert.dom(GROUP).doesNotExist();
    assert.verifySteps(["confirmed"]);
  });

  test("the focus moves to the cancel button, and comes back on cancel", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{remove}}>Clear all</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);

    assert.dom(CANCEL).isFocused();

    await click(CANCEL);

    assert.verifySteps([]);
    assert.dom(GROUP).doesNotExist();
    assert.dom(TRIGGER).isFocused();
  });

  test("Escape goes back to the first state", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{remove}}>Clear all</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);
    await triggerKeyEvent(CANCEL, "keydown", "Escape");

    assert.verifySteps([]);
    assert.dom(GROUP).doesNotExist();
    assert.dom(TRIGGER).isFocused();
  });

  test("cancel slides the confirm step back under the copy, and then removes it", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{remove}}>Clear all</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);

    for (const animation of document.getAnimations()) animation.finish();

    const full = widthOf(find(GROUP));
    const cancelled = click(CANCEL);

    await waitUntil(() => find(GROUP)?.hasAttribute("inert"));

    /**
     * The first-state button shows under the sliding step, and has the focus already.
     */
    assert.dom(TRIGGER).isFocused();
    assert.dom(TRIGGER).hasStyle({ visibility: "visible" });

    const parts = slideOf(find(GROUP));
    const [back] = parts;

    assert.strictEqual(parts.length, 3, "the step, cancel, and confirm slide back");
    assert.deepEqual(
      parts.map((part) => part.startTime),
      parts.map(() => back?.startTime),
      "all parts turn in the same frame",
    );

    /**
     * `none` does not blend with an inset, and the buttons would vanish halfway.
     */
    assert.deepEqual(
      parts.map(
        (part) => (part.effect as KeyframeEffect).getKeyframes()[0]?.["clipPath"] === "none",
      ),
      parts.map(() => false),
      "each part starts from a clip that blends",
    );

    if (back) back.currentTime = Number(back.effect?.getComputedTiming().duration) / 2;

    const halfway = widthOf(find(GROUP));
    const copy = widthOf(find(ECHO));

    assert.true(halfway < full, `${halfway} < ${full}`);
    assert.true(halfway > copy, `${halfway} > ${copy}`);

    await cancelled;

    assert.verifySteps([]);
    assert.dom(GROUP).doesNotExist();
    assert.dom(TRIGGER).isFocused();
  });

  test("a click on the first-state button while the step slides back opens it again from there", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{remove}}>Clear all</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);

    for (const animation of document.getAnimations()) animation.finish();

    void click(CANCEL);

    await waitUntil(() => find(GROUP)?.hasAttribute("inert"));

    const [back] = slideOf(find(GROUP));

    /**
     * Paused, so the slide does not go on closing while the click runs.
     */
    back?.pause();

    if (back) back.currentTime = Number(back.effect?.getComputedTiming().duration) / 2;

    const halfway = widthOf(find(GROUP));

    await click(TRIGGER);

    const [again] = slideOf(find(GROUP));
    const [from, to] = (again?.effect as KeyframeEffect | undefined)?.getKeyframes() ?? [];

    assert.notStrictEqual(again, back, "a new slide opens the step");
    assert.true(
      Math.abs(parseFloat(String(from?.["width"])) - halfway) < 1,
      `it starts from where the step was: ${String(from?.["width"])}, ${halfway}px`,
    );
    assert.true(parseFloat(String(to?.["width"])) > halfway, "and it opens");
    assert.dom(GROUP).doesNotHaveAttribute("inert");
    assert.dom(CANCEL).isFocused();

    again?.finish();
    await settled();

    assert.dom(GROUP).exists();
    assert.dom(".nvp__inline-confirm-button").hasAttribute("data-confirming");

    await click(CONFIRM);

    assert.verifySteps(["confirmed"]);
  });

  test("the timeout waits while the focus is inside, and does not take the focus", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <button type="button" id="elsewhere">Elsewhere</button>
        <InlineConfirmButton @timeout={{20}} @onConfirm={{remove}}>Clear all</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);
    await new Promise((resolve) => setTimeout(resolve, 60));
    await settled();

    assert.dom(GROUP).exists("the focus is in the confirm step, so the time stops");

    await blur(CANCEL);
    (find("#elsewhere") as HTMLElement).focus();
    await new Promise((resolve) => setTimeout(resolve, 60));
    await settled();

    assert.verifySteps([]);
    assert.dom(GROUP).doesNotExist();
    assert.dom("#elsewhere").isFocused();
  });

  test("a promise from @onConfirm disables both buttons until it settles", async function (assert) {
    const request = deferred();
    const remove = () => {
      assert.step("confirmed");

      return request.promise;
    };

    await render(
      <template>
        <InlineConfirmButton @pendingLabel="Deleting…" @onConfirm={{remove}}>Delete file</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);

    /**
     * The promise is still pending, so settled() would wait for it.
     */
    void click(CONFIRM);
    await new Promise((resolve) => setTimeout(resolve, 0));

    assert.dom(GROUP).hasAttribute("data-pending");
    assert.dom(GROUP).hasAttribute("aria-busy", "true");
    assert.dom(TAB).hasText("Deleting…");
    assert.dom(CONFIRM).hasAttribute("aria-disabled");
    assert.dom(CANCEL).hasAttribute("aria-disabled");

    void click(CONFIRM);
    void click(CANCEL);
    (find(CONFIRM) as HTMLElement).dispatchEvent(
      new KeyboardEvent("keydown", { key: "Escape", bubbles: true }),
    );
    await new Promise((resolve) => setTimeout(resolve, 0));

    assert.dom(GROUP).exists("cancel and Escape do nothing while pending");

    (find(CONFIRM) as HTMLElement).focus();
    request.resolve();
    await settled();

    assert.verifySteps(["confirmed"]);
    assert.dom(GROUP).doesNotHaveAttribute("data-pending");
    assert.dom(TAB).hasText("Done");

    /**
     * The success message stays for a second.
     */
    await waitUntil(() => !find(GROUP), { timeout: 3000 });
    await settled();

    assert.dom(TRIGGER).isFocused();
  });

  test("a rejected promise goes back to the first state", async function (assert) {
    const request = deferred();
    const remove = () => request.promise;

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{remove}}>Delete file</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);
    void click(CONFIRM);
    await new Promise((resolve) => setTimeout(resolve, 0));

    assert.dom(GROUP).hasAttribute("data-pending");

    request.reject(new Error("offline"));
    await settled();

    assert.dom(GROUP).doesNotExist();
    assert.dom(TRIGGER).exists();
  });

  test("an icon-only button takes its name from @label", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton
          @label="Remove file"
          @confirmLabel="Remove"
          @onConfirm={{remove}}
        >🗑</InlineConfirmButton>
      </template>,
    );

    assert.dom(TRIGGER).hasAttribute("aria-label", "Remove file");

    await click(TRIGGER);
    await click(CONFIRM);

    assert.verifySteps(["confirmed"]);
  });

  test("the first-state button keeps its place, so the content next to it does not move", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <div style="display: flex; gap: 4px">
          <InlineConfirmButton @label="Remove file" @onConfirm={{remove}}>🗑</InlineConfirmButton>
          <span id="next">next</span>
        </div>
      </template>,
    );

    const before = find("#next")?.getBoundingClientRect();

    await click(TRIGGER);

    const after = find("#next")?.getBoundingClientRect();

    assert.strictEqual(after?.left, before?.left);
    assert.strictEqual(after?.top, before?.top);
    assert.dom(".nvp__inline-confirm-button").hasAttribute("data-confirming");
  });

  test("the confirm step unfolds toward the side with room", async function (assert) {
    const clear = () => assert.step("confirmed");

    await render(
      <template>
        <div id="no-room" style="overflow: hidden; width: 40rem">
          <InlineConfirmButton @onConfirm={{clear}}>Clear</InlineConfirmButton>
        </div>
        <div id="room" style="overflow: hidden; width: 40rem; padding-inline-start: 30rem">
          <InlineConfirmButton @onConfirm={{clear}}>Clear</InlineConfirmButton>
        </div>
      </template>,
    );

    await click(`#no-room ${TRIGGER}`);

    assert.dom(`#no-room ${GROUP}`).hasAttribute("data-side", "start", "no room before the button");

    await click(`#room ${TRIGGER}`);

    assert.dom(`#room ${GROUP}`).hasAttribute("data-side", "end", "room before the button");
    assert.verifySteps([]);
  });

  test("the buttons do not move after the confirm step picks its side", async function (assert) {
    const clear = () => assert.step("confirmed");

    await render(
      <template>
        <div style="overflow: hidden; width: 40rem">
          <InlineConfirmButton @onConfirm={{clear}}>Clear</InlineConfirmButton>
        </div>
      </template>,
    );

    await click(TRIGGER);

    assert.dom(GROUP).hasAttribute("data-side", "start");

    const moves = (find(GROUP)?.getAnimations({ subtree: true }) ?? [])
      .filter((animation) => animation instanceof CSSTransition)
      .map((transition) => transition.transitionProperty)
      .filter((property) => /order|margin|radius/.test(property));

    assert.deepEqual(moves, []);
    assert.verifySteps([]);
  });

  test("the confirm step is in the top layer, with hints behind its buttons", async function (assert) {
    const clear = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{clear}}>Clear</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);

    assert.dom(GROUP).matchesSelector(":popover-open");
    assert.dom(`${GROUP} > .nvp__inline-confirm-button__kbd-hints kbd`).hasText("esc");

    /**
     * The hints are in the step, under its buttons.
     * The top layer ignores z-index, so separate popovers would paint on top.
     */
    assert.dom(`${GROUP} > .nvp__inline-confirm-button__tab`).exists();

    /**
     * Synthetic clicks do not count as pointer input for :focus-visible,
     * so the test sets the focus ring of each case.
     */
    const focusCancel = (focusVisible: boolean) => {
      const cancel = find(CANCEL) as HTMLElement;

      cancel.blur();

      /** The DOM types have `focusVisible` from TypeScript 6 on. */
      const options: FocusOptions & { focusVisible?: boolean } = { focusVisible };

      cancel.focus(options);

      /**
       * The hint fades. The end value matters here.
       */
      void getComputedStyle(find(HINT) as Element).opacity;

      for (const animation of document.getAnimations()) animation.finish();
    };

    focusCancel(false);

    assert.dom(HINT).hasStyle({ opacity: "0" }, "after a click, there is no focus ring");

    focusCancel(true);

    assert.dom(HINT).hasStyle({ opacity: "1" }, "a keyboard user sees the hint");

    for (const hint of document.querySelectorAll<HTMLElement>(
      ".nvp__inline-confirm-button__kbd-hints, .nvp__inline-confirm-button__tab",
    )) {
      assert.strictEqual(getComputedStyle(hint).zIndex, "-1");
    }

    await triggerKeyEvent(CANCEL, "keydown", "Escape");

    assert.dom(GROUP).doesNotExist();
    assert.dom(".nvp__inline-confirm-button__kbd-hints").doesNotExist();
    assert.verifySteps([]);
  });

  test("a press outside the confirm step cancels it", async function (assert) {
    const remove = () => assert.step("confirmed");
    const other = () => assert.step("other");

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{remove}}>Delete file</InlineConfirmButton>
        <button id="other" type="button" {{on "click" other}}>Other</button>
      </template>,
    );

    await click(TRIGGER);
    await triggerEvent(ECHO, "pointerdown");

    assert.dom(GROUP).exists("a press on the step itself does not cancel");

    /**
     * The click helper fires no pointerdown, but browsers do.
     */
    await triggerEvent("#other", "pointerdown");
    await click("#other");

    assert.dom(GROUP).doesNotExist();
    assert.verifySteps(["other"], "the press still reaches its target");
    assert.dom(TRIGGER).isNotFocused();
  });

  test("a click on the copy asks the user to confirm or cancel", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @onConfirm={{remove}}>Delete file</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);

    assert.notStrictEqual(
      getComputedStyle(find(ECHO) as Element).boxShadow,
      "none",
      "the copy looks pressed",
    );

    /**
     * The copy is inert, so a real click on it lands on the group.
     */
    const echo = (find(ECHO) as HTMLElement).getBoundingClientRect();

    await triggerEvent(GROUP, "click", {
      clientX: echo.left + echo.width / 2,
      clientY: echo.top + echo.height / 2,
    });
    await waitUntil(() => find(GROUP)?.hasAttribute("data-nudged"));

    assert.dom(TAB).hasText("please confirm or cancel");
    assert.dom(GROUP).exists("the click does not cancel");
    assert.verifySteps([]);

    const nudge = () =>
      (find(TAB)?.getAnimations() ?? []).find(
        (animation) =>
          (animation as CSSAnimation).animationName === "nvp-inline-confirm-button-nudge",
      );

    nudge()?.finish();
    assert.strictEqual(nudge()?.playState, "finished");

    await triggerEvent(GROUP, "click", {
      clientX: echo.left + echo.width / 2,
      clientY: echo.top + echo.height / 2,
    });

    assert.strictEqual(nudge()?.playState, "running", "a second click shakes the tab again");
    assert.dom(TAB).hasText("please confirm or cancel");
  });

  test("a disabled button does not ask", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton @disabled="Nothing to clear" @onConfirm={{remove}}>Clear all</InlineConfirmButton>
      </template>,
    );

    await click(TRIGGER);

    assert.dom(GROUP).doesNotExist();
    assert.verifySteps([]);
  });

  test("forwards @variant, @confirmVariant and attributes", async function (assert) {
    const remove = () => assert.step("confirmed");

    await render(
      <template>
        <InlineConfirmButton
          @variant="danger"
          @confirmVariant="primary"
          @onConfirm={{remove}}
          data-test-clear
        >Clear all</InlineConfirmButton>
      </template>,
    );

    assert.dom(TRIGGER).hasAttribute("data-variant", "danger");
    assert.dom(TRIGGER).hasAttribute("data-test-clear");

    await click(TRIGGER);

    assert.dom(CONFIRM).hasAttribute("data-variant", "primary");
  });
  module("keys", function () {
    /**
     * Tabster moves the focus for these keys, on the element that has the focus.
     */
    const press = async (key: string, options: { shiftKey?: boolean } = {}) => {
      const focused = document.activeElement;

      if (!focused) throw new Error("Nothing has the focus");

      await triggerKeyEvent(focused, "keydown", key, options);
    };

    test("Tab and the arrows cycle through the confirm step", async function (assert) {
      const remove = () => assert.step("confirmed");

      await render(
        <template>
          <button type="button">Before</button>
          <InlineConfirmButton @onConfirm={{remove}}>Clear all</InlineConfirmButton>
          <button type="button">After</button>
        </template>,
      );

      await click(TRIGGER);

      assert.dom(CANCEL).isFocused();

      await press("Tab");
      assert.dom(CONFIRM).isFocused("Tab moves to confirm");

      await press("Tab");
      assert.dom(CANCEL).isFocused("Tab wraps to cancel");

      await press("Tab");
      assert.dom(CONFIRM).isFocused("Tab moves to confirm again");

      await press("Tab", { shiftKey: true });
      assert.dom(CANCEL).isFocused("Shift+Tab moves to cancel");

      await press("Tab", { shiftKey: true });
      assert.dom(CONFIRM).isFocused("Shift+Tab wraps to confirm");

      await press("Tab", { shiftKey: true });
      assert.dom(CANCEL).isFocused("Shift+Tab moves to cancel again");

      await press("ArrowLeft");
      assert.dom(CONFIRM).isFocused("the arrows wrap");

      await press("ArrowRight");
      assert.dom(CANCEL).isFocused("the arrows wrap back");

      assert.verifySteps([]);
      assert.dom(GROUP).exists();

      await press("Escape");

      assert.dom(GROUP).doesNotExist();
      assert.dom(TRIGGER).isFocused();
    });
  });
});
