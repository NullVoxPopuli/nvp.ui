import { tracked } from "@glimmer/tracking";
import { fn } from "@ember/helper";
import { on } from "@ember/modifier";
import { htmlSafe } from "@ember/template";
import {
  click,
  focus,
  render,
  settled,
  tab,
  triggerEvent,
  triggerKeyEvent,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button, ButtonGroup, Menu, ToggleButton, Toolbar } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

import type { TOC } from "@ember/component/template-only";

const bold = tracked(false);
const toggleBold = () => (bold.value = !bold.value);

const Editor = <template>
  <button type="button" data-test="before">Before</button>
  <Toolbar aria-label="Text formatting">
    <ButtonGroup aria-label="Style">
      <ToggleButton
        data-test="bold"
        @pressed={{bold.value}}
        @onClick={{toggleBold}}
      >Bold</ToggleButton>
      <ToggleButton data-test="italic" @pressed={{false}}>Italic</ToggleButton>
    </ButtonGroup>
    <ButtonGroup aria-label="Alignment">
      <ToggleButton data-test="left" @pressed={{true}}>Left</ToggleButton>
      <ToggleButton data-test="right" @pressed={{false}}>Right</ToggleButton>
    </ButtonGroup>
    <ButtonGroup aria-label="Insert">
      <Button data-test="link">Link</Button>
      <Menu as |menu|>
        <menu.Trigger data-test="more">More</menu.Trigger>
        <menu.Content as |Items|>
          <Items.Item>Code</Items.Item>
        </menu.Content>
      </Menu>
    </ButtonGroup>
  </Toolbar>
  <button type="button" data-test="after">After</button>
</template>;

function press(key: string) {
  const focused = document.activeElement;

  if (!focused) throw new Error("Nothing has the focus");

  return triggerKeyEvent(focused, "keydown", key);
}

module("Toolbar", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  hooks.beforeEach(function () {
    bold.value = false;
  });

  test("is a toolbar with a name and an orientation", async function (assert) {
    await render(<template><Editor /></template>);

    assert.dom('[role="toolbar"]').hasAttribute("aria-label", "Text formatting");
    assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "horizontal");
    assert.dom('[role="toolbar"] [role="group"]').exists({ count: 3 });
    assert.dom('[role="group"][aria-label="Alignment"]').exists();
  });

  test("vertical toolbars say so", async function (assert) {
    await render(
      <template>
        <Toolbar @orientation="vertical" aria-label="Tools">
          <Button>Pen</Button>
        </Toolbar>
      </template>,
    );

    assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "vertical");
  });

  test("the arrow keys move the focus through all groups", async function (assert) {
    await render(<template><Editor /></template>);

    await focus('[data-test="bold"]');

    for (const name of ["italic", "left", "right", "link", "more"]) {
      await press("ArrowRight");
      assert.dom(`[data-test="${name}"]`).isFocused(`ArrowRight to ${name}`);
    }

    await press("ArrowRight");
    assert.dom('[data-test="more"]').isFocused("no wrap after the last control");

    await press("ArrowLeft");
    assert.dom('[data-test="link"]').isFocused("ArrowLeft goes back");
  });

  test("Home and End go to the first and the last control", async function (assert) {
    await render(<template><Editor /></template>);

    await focus('[data-test="left"]');

    await press("End");
    assert.dom('[data-test="more"]').isFocused();

    await press("Home");
    assert.dom('[data-test="bold"]').isFocused();
  });

  test("the toolbar is one tab stop, and remembers the last control", async function (assert) {
    await render(<template><Editor /></template>);

    await focus('[data-test="before"]');

    await tab();
    assert.dom('[data-test="bold"]').isFocused("Tab goes to the first control");

    await tab();
    assert.dom('[data-test="after"]').isFocused("Tab leaves the toolbar");

    await focus('[data-test="bold"]');
    await press("ArrowRight");
    await press("ArrowRight");
    assert.dom('[data-test="left"]').isFocused();

    await tab({ backwards: true });
    assert.dom('[data-test="before"]').isFocused("Shift+Tab leaves the toolbar");

    await tab();
    assert.dom('[data-test="left"]').isFocused("Tab comes back to the last control");
  });

  test("a ToggleButton in the toolbar toggles its pressed state", async function (assert) {
    await render(<template><Editor /></template>);

    assert.dom('[data-test="bold"]').hasAttribute("aria-pressed", "false");

    await click('[data-test="bold"]');

    assert.dom('[data-test="bold"]').hasAttribute("aria-pressed", "true");
    assert.dom('[data-test="left"]').hasAttribute("aria-pressed", "true");
  });

  module("labels", function () {
    const Labeled: TOC<{
      Args: {
        step: (name: string, event: Event) => void;
        showOn?: "touch" | "always";
        orientation?: "horizontal" | "vertical";
      };
    }> = <template>
      <Toolbar aria-label="Editor" @orientation={{@orientation}} as |t|>
        <button
          type="button"
          data-test="max"
          title="Maximize editor"
          {{on "click" (fn @step "max")}}
        >
          <span aria-hidden="true">▢</span>
          <t.Label>Maximize editor</t.Label>
        </button>
        <a href="#" data-test="docs" {{on "click" (fn @step "docs")}}>
          <span aria-hidden="true">?</span>
          <t.Label>Docs</t.Label>
        </a>
        <t.LabelsToggle @showOn={{@showOn}} data-test="labels" />
      </Toolbar>
      <p data-test="outside">Outside</p>
    </template>;

    /**
     * The controls move with CSS transitions, which test waiters do not see.
     */
    const animationsDone = () =>
      Promise.all(document.getAnimations().map((animation) => animation.finished));
    const nextFrame = () => new Promise((resolve) => requestAnimationFrame(resolve));
    const wait = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

    test("labels name the controls, but show only after the toggle", async function (assert) {
      const step = (name: string, event: Event) => {
        event.preventDefault();
        assert.step(name);
      };

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      assert.dom('[data-test="max"] .nvp__toolbar__label').hasText("Maximize editor");
      assert.dom('[data-test="max"] .nvp__toolbar__label').hasStyle({ opacity: "0" });
      assert.dom('[role="toolbar"]').doesNotHaveAttribute("data-labels");
      assert.dom('[data-test="labels"]').hasAttribute("aria-pressed", "false");

      await click('[data-test="labels"]');
      await animationsDone();

      assert.dom('[data-test="max"] .nvp__toolbar__label').hasStyle({ opacity: "1" });
      assert.dom('[data-test="docs"] .nvp__toolbar__label').hasStyle({ opacity: "1" });
      assert.dom('[role="toolbar"]').hasAttribute("data-labels");
      assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "vertical");
      assert.dom('[data-test="labels"]').hasAttribute("aria-pressed", "true");

      await click('[data-test="labels"]');
      await animationsDone();

      assert.dom('[data-test="max"] .nvp__toolbar__label').hasStyle({ opacity: "0" });
      assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "horizontal");
      assert.verifySteps([]);
    });

    const controls = ['[data-test="max"]', '[data-test="docs"]', '[data-test="labels"]'];
    const box = (selector: string) => document.querySelector(selector)?.getBoundingClientRect();
    const ascending = (values: number[]) => values.toSorted((a, b) => a - b);
    const descending = (values: number[]) => values.toSorted((a, b) => b - a);

    test("the menu of a row starts at the right end of the row", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      const lefts = controls.map((selector) => box(selector)?.left ?? 0);

      assert.deepEqual(lefts, ascending(lefts), "in the row, the order is left to right");

      await click('[data-test="labels"]');
      await animationsDone();

      const tops = controls.map((selector) => box(selector)?.top ?? 0);

      assert.deepEqual(tops, descending(tops), "in the menu, the last control is at the top");
      assert.verifySteps([]);
    });

    test("a second tap during the change turns it around", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      const top = () => box('[data-test="max"]')?.top ?? 0;
      const start = top();

      await click('[data-test="labels"]');
      await animationsDone();

      const end = top();

      await click('[data-test="labels"]');
      await animationsDone();
      await click('[data-test="labels"]');
      await wait(100);

      const middle = top();

      await click('[data-test="labels"]');
      await nextFrame();

      const turned = top();

      await wait(60);

      const back = top();

      await animationsDone();

      assert.true(middle > start, "the control moves down to the menu");
      assert.true(turned < end, "it turns around before it is in the menu");
      assert.true(back < turned, "it goes back up from where it was");
      assert.strictEqual(top(), start, "it ends in the row");
      assert.dom('[role="toolbar"]').doesNotHaveAttribute("data-labels");
      assert.verifySteps([]);
    });

    test("the menu of a column keeps the order of the column", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(
        <template><Labeled @step={{step}} @showOn="always" @orientation="vertical" /></template>,
      );

      await click('[data-test="labels"]');
      await animationsDone();

      const tops = controls.map((selector) => box(selector)?.top ?? 0);

      assert.deepEqual(tops, ascending(tops));
      assert.verifySteps([]);
    });

    test("in a vertical toolbar, the icons keep their places when the labels show", async function (assert) {
      await render(
        <template>
          <Toolbar aria-label="Editor" @orientation="vertical" as |t|>
            <Button @variant="bare" data-test="button">
              <svg class="icon" width="1em" height="1em" aria-hidden="true"><rect
                  width="100%"
                  height="100%"
                /></svg>
              <t.Label>A Button with a long label</t.Label>
            </Button>
            <button type="button" data-test="plain">
              <svg class="icon" width="1em" height="1em" aria-hidden="true"><rect
                  width="100%"
                  height="100%"
                /></svg>
              <t.Label>Plain</t.Label>
            </button>
            <a href="#" data-test="link">
              <svg class="icon" width="1em" height="1em" aria-hidden="true"><rect
                  width="100%"
                  height="100%"
                /></svg>
              <t.Label>Link</t.Label>
            </a>
            <t.LabelsToggle @showOn="always" data-test="labels" />
          </Toolbar>
        </template>,
      );

      const icons = () =>
        Array.from(document.querySelectorAll<HTMLElement>(".icon, [data-test='labels'] svg")).map(
          (icon) => {
            const { top, bottom } = icon.getBoundingClientRect();

            return `${Math.round(top)}-${Math.round(bottom)}`;
          },
        );

      const before = icons();
      const height = (selector: string) =>
        document.querySelector(selector)?.getBoundingClientRect().height;

      assert.strictEqual(
        height('[data-test="labels"]'),
        height('[data-test="button"]'),
        "the toggle is as tall as a Button",
      );

      await click('[data-test="labels"]');
      await animationsDone();

      assert.deepEqual(icons(), before, "the labels show, and the icons do not move up or down");

      await click('[data-test="labels"]');
      await animationsDone();

      assert.deepEqual(icons(), before, "the labels hide, and the icons are back");
    });

    test("in a vertical toolbar, a label that stays in flow while it hides does not move its icon", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(
        <template><Labeled @step={{step}} @showOn="always" @orientation="vertical" /></template>,
      );

      const icons = () =>
        Array.from(document.querySelectorAll<HTMLElement>('[role="toolbar"] [aria-hidden="true"]'))
          .map((icon) => {
            const { left, top } = icon.getBoundingClientRect();

            return `${Math.round(left)},${Math.round(top)}`;
          })
          .join(" ");

      await click('[data-test="labels"]');
      await animationsDone();

      const open = icons();

      await click('[data-test="labels"]');

      /**
       * A label leaves the layout 100ms after the labels hide.
       * Until then it is in flow, without the styles of the open menu.
       */
      for (const label of document.querySelectorAll<HTMLElement>(".nvp__toolbar__label")) {
        label.style.transition = "none";
        label.style.position = "static";
      }

      assert.strictEqual(icons(), open, "the icons stay where they were in the menu");

      await animationsDone();
      assert.verifySteps([]);
    });

    /**
     * When every running transition of the change ends, from the click.
     */
    const changeEnds = () =>
      document
        .getAnimations()
        .reduce(
          (end, animation) =>
            Math.max(end, Number(animation.effect?.getComputedTiming().endTime ?? 0)),
          0,
        );

    /**
     * The first value of the background slide, for example "100% 0%" for a slide from the top.
     */
    const backgroundStart = () => {
      const slide = document
        .getAnimations()
        .find(
          (animation) =>
            animation instanceof CSSTransition &&
            animation.transitionProperty === "background-size",
        );

      return (slide?.effect as KeyframeEffect | undefined)?.getKeyframes()[0]?.["backgroundSize"];
    };

    const toolbar = () => {
      const element = document.querySelector<HTMLElement>('[role="toolbar"]');

      if (!element) throw new Error("No toolbar");

      return element;
    };

    /**
     * Stops every transition of the change at one time, in ms from the click.
     */
    const seek = (ms: number) => {
      for (const animation of document.getAnimations()) {
        animation.pause();
        animation.currentTime = ms;
      }
    };

    test("in a horizontal toolbar, the change takes 200ms, and the background slides from the top after the icons", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      await click('[data-test="labels"]');

      assert.true(changeEnds() <= 200, `the labels show in ${changeEnds()}ms`);
      assert.strictEqual(backgroundStart(), "100% 0%", "the background slides from the top");

      await animationsDone();

      const menu = box('[data-test="max"]')?.top ?? 0;

      await click('[data-test="labels"]');

      assert.true(changeEnds() <= 200, `the labels hide in ${changeEnds()}ms`);

      seek(100);

      assert.notEqual(box('[data-test="max"]')?.top, menu, "the icons move back to the row");
      assert.strictEqual(
        getComputedStyle(toolbar()).backgroundSize,
        "100% 100%",
        "the background waits for the icons",
      );

      seek(200);

      assert.strictEqual(
        getComputedStyle(toolbar()).backgroundSize,
        "100% 0%",
        "then it slides up",
      );
      assert.verifySteps([]);
    });

    test("in a vertical toolbar, the controls grow with their labels in 200ms", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(
        <template><Labeled @step={{step}} @showOn="always" @orientation="vertical" /></template>,
      );

      /**
       * As at the right edge of an editor: the toolbar is as wide as its controls.
       */
      toolbar().style.inlineSize = "fit-content";
      toolbar().style.marginInlineStart = "auto";

      const width = () => Math.round(box('[data-test="labels"]')?.width ?? 0);
      const icon = () => Math.round(box('[data-test="labels"] svg')?.left ?? 0);
      const closed = width();
      const place = icon();

      await click('[data-test="labels"]');

      assert.true(changeEnds() <= 200, `the labels show in ${changeEnds()}ms`);

      seek(0);
      assert.strictEqual(width(), closed, "the toggle starts as wide as its icon");

      seek(70);

      const middle = width();

      assert.true(middle > closed, `the toggle grows (${middle}px)`);

      seek(200);

      const open = width();

      assert.true(open > middle, `the toggle ends as wide as its label (${open}px)`);
      assert.strictEqual(icon(), place, "the icon stays in its place");

      await click('[data-test="labels"]');

      assert.true(changeEnds() <= 200, `the labels hide in ${changeEnds()}ms`);

      seek(70);

      const shrinking = width();

      assert.true(shrinking < open, `the toggle shrinks (${shrinking}px)`);
      assert.true(shrinking > closed, "it is still wider than its icon");
      assert.strictEqual(icon(), place, "the icon stays in its place");

      seek(200);
      assert.strictEqual(width(), closed, "the toggle is as wide as its icon again");
      assert.verifySteps([]);
    });

    test("in the reversed menu, the arrow keys follow the screen", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);
      await click('[data-test="labels"]');

      await triggerKeyEvent('[data-test="labels"]', "keydown", "ArrowDown");
      assert.dom('[data-test="docs"]').isFocused("Down goes to the control below");

      await triggerKeyEvent('[data-test="docs"]', "keydown", "ArrowDown");
      assert.dom('[data-test="max"]').isFocused();

      await triggerKeyEvent('[data-test="max"]', "keydown", "ArrowDown");
      assert.dom('[data-test="max"]').isFocused("the bottom control stays focused");

      await triggerKeyEvent('[data-test="max"]', "keydown", "ArrowUp");
      assert.dom('[data-test="docs"]').isFocused("Up goes to the control above");

      await triggerKeyEvent('[data-test="docs"]', "keydown", "Home");
      assert.dom('[data-test="labels"]').isFocused("Home goes to the top");

      await triggerKeyEvent('[data-test="labels"]', "keydown", "End");
      assert.dom('[data-test="max"]').isFocused("End goes to the bottom");

      assert.verifySteps([]);
    });

    test("an action runs and hides the labels", async function (assert) {
      const step = (name: string, event: Event) => {
        event.preventDefault();
        assert.step(name);
      };

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      await click('[data-test="labels"]');
      await click('[data-test="max"]');

      assert.verifySteps(["max"]);
      assert.dom('[role="toolbar"]').doesNotHaveAttribute("data-labels");

      await click('[data-test="labels"]');
      await click('[data-test="docs"]');

      assert.verifySteps(["docs"]);
      assert.dom('[role="toolbar"]').doesNotHaveAttribute("data-labels");
    });

    test("Escape hides the labels and focuses the toggle", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      await click('[data-test="labels"]');
      await focus('[data-test="max"]');
      await press("Escape");

      assert.dom('[role="toolbar"]').doesNotHaveAttribute("data-labels");
      assert.dom('[data-test="labels"]').isFocused();
      assert.verifySteps([]);
    });

    test("a tap outside of the toolbar hides the labels", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      await click('[data-test="labels"]');
      await triggerEvent('[data-test="outside"]', "pointerdown");

      assert.dom('[role="toolbar"]').doesNotHaveAttribute("data-labels");
      assert.verifySteps([]);
    });

    test("by default, the toggle shows only on touch screens", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} /></template>);

      assert.dom('[data-test="labels"]').hasAttribute("data-show-on", "touch");

      if (matchMedia("(any-pointer: coarse)").matches) {
        assert.dom('[data-test="labels"]').isVisible();
      } else {
        assert.dom('[data-test="labels"]').isNotVisible();
      }
    });
  });

  module("auto orientation", function () {
    const frame = (width: string, height: string) =>
      htmlSafe(`container-type: size; position: relative; width: ${width}; height: ${height};`);

    const Framed: TOC<{ Args: { width: string; height: string } }> = <template>
      <div data-test="frame" style={{frame @width @height}}>
        <Toolbar
          @orientation="auto"
          aria-label="Zoom"
          style="position: absolute; top: 0; right: 0;"
        >
          <Button>In</Button>
          <Button>Out</Button>
          <Button>Fit</Button>
        </Toolbar>
      </div>
    </template>;

    /**
     * Records each change of aria-orientation after the first render.
     * It starts before the render, because the first change can come before render() returns.
     */
    const recordOrientation = (assert: Assert) => {
      const observer = new MutationObserver((records) => {
        for (const record of records) {
          if (record.target instanceof Element) {
            assert.step(record.target.getAttribute("aria-orientation") ?? "none");
          }
        }
      });

      observer.observe(document.querySelector("#ember-testing") ?? document.body, {
        subtree: true,
        attributeFilter: ["aria-orientation"],
      });

      return observer;
    };

    /**
     * The ResizeObserver and the render after it take a few frames.
     */
    const frames = async (count: number) => {
      for (let i = 0; i < count; i++) {
        await new Promise((resolve) => requestAnimationFrame(resolve));
      }

      await settled();
    };

    test("a narrow container makes the toolbar vertical", async function (assert) {
      const observer = recordOrientation(assert);

      await render(<template><Framed @width="300px" @height="400px" /></template>);

      await frames(5);
      observer.disconnect();

      assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "vertical");
      assert.verifySteps(["vertical"]);
    });

    test("a wide container keeps the toolbar horizontal", async function (assert) {
      const observer = recordOrientation(assert);

      await render(<template><Framed @width="600px" @height="400px" /></template>);

      await frames(5);
      observer.disconnect();

      assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "horizontal");
      assert.verifySteps([]);
    });

    test("a column that does not fit stays a row", async function (assert) {
      const observer = recordOrientation(assert);

      await render(<template><Framed @width="300px" @height="60px" /></template>);

      await frames(5);
      observer.disconnect();

      assert.dom('[role="toolbar"]').hasAttribute("aria-orientation", "horizontal");
      assert.verifySteps(["vertical", "horizontal"], "the toolbar measures the column once");
    });
  });
});
