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
      {{! A toolbar with labels sits in a corner, so its menu goes over the content. }}
      <div style="position: relative; height: 200px;">
        <Toolbar
          aria-label="Editor"
          @orientation={{@orientation}}
          style="position: absolute; top: 0; right: 0;"
          as |t|
        >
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
      </div>
      <p data-test="outside">Outside</p>
    </template>;

    /**
     * Test waiters do not see the animations of the change.
     */
    const animationsDone = () =>
      Promise.all(document.getAnimations().map((animation) => animation.finished));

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

    /**
     * Stops all animations of the change at a part of its time: 0 is the start, 1 is the end.
     */
    const stopAt = (part: number, animations = document.getAnimations()) => {
      const end = Math.max(
        ...animations.map((animation) => Number(animation.effect?.getComputedTiming().endTime)),
      );

      for (const animation of animations) {
        animation.pause();
        animation.currentTime = end * part;
      }
    };

    /**
     * The values of `read` at 41 moments of the change, from its start to its end.
     */
    const during = (read: () => number[]) => {
      const frames: number[][] = [];
      const animations = document.getAnimations();

      for (let i = 0; i <= 40; i++) {
        stopAt(i / 40, animations);
        frames.push(read());
      }

      for (const animation of animations) animation.finish();

      return frames;
    };

    /**
     * For each value: the largest change between two moments, as a part of its range.
     * A value that goes from one end of its range to the other in one moment gives 1.
     */
    const largestSteps = (frames: number[][]) =>
      (frames[0] ?? []).map((_first, index) => {
        const values = frames.map((frame) => frame[index] ?? 0);
        const range = Math.max(...values) - Math.min(...values);
        const steps = values.slice(1).map((value, i) => Math.abs(value - (values[i] ?? 0)));

        return Math.max(...steps) / Math.max(range, 1);
      });

    /**
     * The width of the part of a control that takes taps.
     * The clip of a control hides its label side, and a hidden part takes no taps.
     * Controls can pass over each other while they move, so all elements at a point count.
     */
    const shownWidth = (selector: string) => {
      const control = document.querySelector(selector);
      const rect = control?.getBoundingClientRect();

      if (!control || !rect) throw new Error(`No ${selector}`);

      const y = rect.top + rect.height / 2;
      const takesTaps = (x: number) =>
        document.elementsFromPoint(x, y).some((element) => control.contains(element));
      let hidden = rect.left;
      let shown = rect.right - 1;

      if (takesTaps(hidden)) return Math.round(rect.width);

      while (shown - hidden > 0.25) {
        const middle = (hidden + shown) / 2;

        if (takesTaps(middle)) shown = middle;
        else hidden = middle;
      }

      return Math.round(rect.right - shown);
    };

    /**
     * `shownWidth` finds an edge with taps, so two reads can differ by a part of a pixel.
     */
    const same = (a: number[] = [], b: number[] = []) =>
      a.length === b.length && a.every((value, index) => Math.abs(value - (b[index] ?? 0)) <= 1);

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

    test("a second tap during the change turns it around from where it is", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      const top = () => box('[data-test="max"]')?.top ?? 0;
      const start = top();

      await click('[data-test="labels"]');
      stopAt(0.4);

      const middle = top();

      assert.true(middle > start, "the control moves down to the menu");

      await click('[data-test="labels"]');
      stopAt(0);

      assert.true(
        Math.abs(top() - middle) < 0.5,
        `the way back starts where the control was (${top()}, ${middle})`,
      );

      const back = document.getAnimations();

      stopAt(0.6, back);

      assert.true(top() < middle, "it goes back up");
      assert.true(top() > start, "and does not jump to the row");

      for (const animation of back) animation.finish();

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

    test("in a horizontal toolbar, the controls move to the menu and grow, with no jump", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      const read = () => {
        const max = box('[data-test="max"]');

        return [max?.right ?? 0, max?.top ?? 0, shownWidth('[data-test="max"]')];
      };
      const names = ["the icon end", "the top", "the shown width"];
      const row = read();

      await click('[data-test="labels"]');

      const showing = during(read);

      assert.true(same(showing[0], row), `the change starts from the row (${String(showing[0])})`);
      assert.true((showing.at(-1)?.[2] ?? 0) > (row[2] ?? 0), "the control grows");
      largestSteps(showing).forEach((part, index) => {
        assert.true(part < 0.25, `the labels show: ${names[index]} has no jump (${part})`);
      });

      await click('[data-test="labels"]');

      const hiding = during(read);

      assert.true(
        same(hiding.at(-1), row),
        `the row is the same as before (${String(hiding.at(-1))})`,
      );
      largestSteps(hiding).forEach((part, index) => {
        assert.true(part < 0.25, `the labels hide: ${names[index]} has no jump (${part})`);
      });
      assert.verifySteps([]);
    });

    test("each label stays next to its icon while the controls move", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(<template><Labeled @step={{step}} @showOn="always" /></template>);

      /**
       * For each control: the distance from its label to its control,
       * across and down.
       */
      const read = () =>
        controls.flatMap((selector) => {
          const control = box(selector);
          const label = box(`${selector} .nvp__toolbar__label`);

          return [
            (control?.right ?? 0) - (label?.right ?? 0),
            (control?.top ?? 0) - (label?.top ?? 0),
          ];
        });

      const row = read();

      await click('[data-test="labels"]');

      const showing = during(read);
      const menu = read();

      await click('[data-test="labels"]');

      const hiding = during(read);

      for (const [frames, first, last] of [
        [showing, row, menu],
        [hiding, menu, row],
      ] as const) {
        for (const frame of frames) {
          frame.forEach((distance, index) => {
            const low = Math.min(first[index] ?? 0, last[index] ?? 0) - 1;
            const high = Math.max(first[index] ?? 0, last[index] ?? 0) + 1;

            const between = distance >= low && distance <= high;

            assert.true(between, `${distance} is between ${low} and ${high}`);
          });
        }
      }

      assert.verifySteps([]);
    });

    test("in a vertical toolbar, the controls grow with their labels, and the icons stay", async function (assert) {
      const step = (name: string) => assert.step(name);

      await render(
        <template><Labeled @step={{step}} @showOn="always" @orientation="vertical" /></template>,
      );

      const icons = () =>
        Array.from(
          document.querySelectorAll('[role="toolbar"] [aria-hidden="true"], [role="toolbar"] svg'),
        )
          .map((icon) => {
            const { left, top } = icon.getBoundingClientRect();

            return `${Math.round(left)},${Math.round(top)}`;
          })
          .join(" ");
      const places = icons();
      const moved = new Set<string>();
      const read = () => {
        if (icons() !== places) moved.add(icons());

        return [shownWidth('[data-test="labels"]'), shownWidth('[data-test="max"]')];
      };
      const column = read();

      await click('[data-test="labels"]');

      const showing = during(read);

      assert.true(
        same(showing[0], column),
        `the change starts from the column (${String(showing[0])})`,
      );
      assert.true((showing.at(-1)?.[0] ?? 0) > (column[0] ?? 0), "the toggle grows");
      largestSteps(showing).forEach((part) => {
        assert.true(part < 0.25, `the labels show with no jump (${part})`);
      });

      await click('[data-test="labels"]');

      const hiding = during(read);

      assert.true(
        same(hiding.at(-1), column),
        `the column is the same as before (${String(hiding.at(-1))})`,
      );
      largestSteps(hiding).forEach((part) => {
        assert.true(part < 0.25, `the labels hide with no jump (${part})`);
      });
      assert.deepEqual(Array.from(moved), [], "no icon moves");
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
