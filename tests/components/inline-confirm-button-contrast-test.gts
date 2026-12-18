import { click, find, render, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { InlineConfirmButton } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

import type { ForcedState } from "../helpers/force-state.ts";

const THEMES = ["theme-light", "theme-dark"] as const;
const VARIANTS = ["danger", "primary", "secondary", "default"] as const;
const BUTTONS = {
  cancel: "[data-cancel]",
  confirm: "[data-confirm]",
} as const;

/**
 * WCAG 1.4.11 asks for 3:1 between the focus indicator and the colors next to it.
 * The inset ring is drawn on the button, so that color is the button background.
 * axe cannot check the text here: it reports elements in the top layer as obscured.
 */
const RING = 3;

type RGB = readonly [number, number, number];

/**
 * A canvas reads any CSS color, also `oklab()` from `color-mix()`, as sRGB.
 * The colors are painted in order, so a translucent color shows what is under it.
 */
function paint(colors: string[]): RGB {
  const context = document.createElement("canvas").getContext("2d", { willReadFrequently: true });

  if (!context) throw new Error("No 2d canvas");

  context.fillStyle = "white";
  context.fillRect(0, 0, 1, 1);

  for (const color of colors) {
    context.fillStyle = color;
    context.fillRect(0, 0, 1, 1);
  }

  const [r = 0, g = 0, b = 0] = context.getImageData(0, 0, 1, 1).data;

  return [r, g, b];
}

/**
 * The backgrounds from the outermost ancestor in.
 * The confirm step is in the top layer, but its own background is opaque,
 * so the ancestors under it do not change the result.
 */
function backgroundsOf(element: Element) {
  const colors: string[] = [];

  for (let current: Element | null = element; current; current = current.parentElement) {
    colors.unshift(getComputedStyle(current).backgroundColor);
  }

  return colors;
}

function luminance(color: RGB) {
  const [r, g, b] = color.map((value) => {
    const channel = value / 255;

    return channel <= 0.03928 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4;
  }) as [number, number, number];

  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

function contrast(a: RGB, b: RGB) {
  const [light, dark] = [luminance(a), luminance(b)].sort((x, y) => y - x) as [number, number];

  return (light + 0.05) / (dark + 0.05);
}

function rgb(color: RGB) {
  return `rgb(${color.join(", ")})`;
}

function ratio(a: RGB, b: RGB) {
  return `${contrast(a, b).toFixed(2)}:1`;
}

/**
 * The color of the inset box-shadow.
 */
function ringColor(element: Element) {
  const shadow = getComputedStyle(element).boxShadow;
  const color = /(rgba?|color|oklab|oklch)\([^)]*\)/.exec(shadow)?.[0];

  if (!color) throw new Error(`No ring in "${shadow}"`);

  return paint([color]);
}

/**
 * `pending` is the time while `@onConfirm` runs.
 * Its buttons are `aria-disabled`, and WCAG 1.4.3 does not ask for text contrast there,
 * but the focus ring still has to show.
 */
const STATES = ["focus", "focus and hover", "focus and active", "pending"] as const;

type State = (typeof STATES)[number];

/**
 * 1:1 is no requirement.
 */
const TEXT: Record<State, number> = {
  focus: 4.5,
  "focus and hover": 4.5,
  "focus and active": 4.5,
  pending: 1,
};

const FORCED: Record<State, ForcedState[]> = {
  focus: ["focus-visible"],
  "focus and hover": ["focus-visible", "hover"],
  "focus and active": ["focus-visible", "active"],
  pending: ["focus-visible"],
};

module("InlineConfirmButton | contrast", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);
  setupForcedStates(hooks);

  for (const theme of THEMES) {
    for (const variant of VARIANTS) {
      for (const state of STATES) {
        for (const [name, selector] of Object.entries(BUTTONS)) {
          test(`${theme}, ${variant} confirm step, ${state}, ${name}`, async function (assert) {
            let finish = () => {};
            const confirm = () =>
              new Promise<void>((resolve) => {
                finish = resolve;
              });

            await render(
              <template>
                <div class={{theme}} style="padding: 1rem">
                  <InlineConfirmButton @confirmVariant={{variant}} @onConfirm={{confirm}}>
                    Clear all
                  </InlineConfirmButton>
                </div>
              </template>,
            );

            await click(".nvp__inline-confirm-button > button");

            /**
             * A slow runner can take more than the `waitUntil` timeout to play the slide.
             */
            for (const animation of document.getAnimations()) animation.finish();

            await waitUntil(() => !find("[data-sliding]"));

            const running = state === "pending" ? click("[data-confirm]") : undefined;

            if (running) await waitUntil(() => find("[data-pending]"));

            const button = find(selector);

            if (!button) throw new Error(`No ${name} button`);

            for (const forced of FORCED[state]) forceState(button, forced);

            const backgrounds = backgroundsOf(button);
            const background = paint(backgrounds);
            const ring = ringColor(button);

            assert.true(
              contrast(ring, background) >= RING,
              `the ring ${rgb(ring)} on ${rgb(background)} is ${ratio(ring, background)}`,
            );

            const text = paint(backgrounds.concat(getComputedStyle(button).color));

            assert.true(
              contrast(text, background) >= TEXT[state],
              `the text ${rgb(text)} on ${rgb(background)} is ${ratio(text, background)}`,
            );

            finish();
            await running;
          });
        }
      }
    }
  }
});
