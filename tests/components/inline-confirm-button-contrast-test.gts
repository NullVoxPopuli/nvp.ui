import { click, find, render, waitUntil } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { InlineConfirmButton } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

import { forceState, setupForcedStates } from "../helpers/force-state.ts";

const THEMES = ["theme-light", "theme-dark"] as const;
const VARIANTS = ["danger", "primary", "secondary", "default"] as const;
const BUTTONS = {
  cancel: "[data-cancel]",
  confirm: "[data-confirm]",
} as const;

/**
 * WCAG 2.4.13 asks for 3:1 between the focused and the unfocused pixels.
 * The inset ring is drawn on the button, so those pixels are the button background.
 * Each line of the ring is 2px, so one line that meets 3:1 is enough.
 * axe cannot check the text here: it reports elements in the top layer as obscured.
 */
const RING = 3;
const TEXT = 4.5;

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
 * The colors of the inset box-shadow: the ring, then the line inside it.
 */
function ringColors(element: Element) {
  const shadow = getComputedStyle(element).boxShadow;
  const colors = shadow.match(/(rgba?|color|oklab|oklch)\([^)]*\)/g);

  if (!colors) throw new Error(`No ring in "${shadow}"`);

  return colors.map((color) => paint([color]));
}

module("InlineConfirmButton | contrast", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);
  setupForcedStates(hooks);

  for (const theme of THEMES) {
    for (const variant of VARIANTS) {
      for (const [name, selector] of Object.entries(BUTTONS)) {
        test(`${theme}, ${variant} confirm step, focused ${name}: the ring meets ${RING}:1, the text ${TEXT}:1`, async function (assert) {
          await render(
            <template>
              <div class={{theme}} style="padding: 1rem">
                <InlineConfirmButton @confirmVariant={{variant}} @onConfirm={{noop}}>
                  Clear all
                </InlineConfirmButton>
              </div>
            </template>,
          );

          await click(".nvp__inline-confirm-button > button");
          await waitUntil(() => !find("[data-sliding]"));

          const button = find(selector);

          if (!button) throw new Error(`No ${name} button`);

          forceState(button, "focus-visible");

          const backgrounds = backgroundsOf(button);
          const background = paint(backgrounds);
          const lines = ringColors(button);
          const text = paint(backgrounds.concat(getComputedStyle(button).color));
          const best = lines.reduce((most, line) => Math.max(most, contrast(line, background)), 0);

          assert.true(
            best >= RING,
            `the ring lines ${lines.map((line) => `${rgb(line)} ${ratio(line, background)}`).join(", ")} on ${rgb(background)}`,
          );
          assert.true(
            contrast(text, background) >= TEXT,
            `the text ${rgb(text)} on ${rgb(background)} is ${ratio(text, background)}`,
          );
        });
      }
    }
  }
});

function noop() {}
