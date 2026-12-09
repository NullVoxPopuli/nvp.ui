import { click, find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { InlineConfirmButton, Menu } from "#src/index.ts";

import { setupTabster } from "ember-primitives/test-support";

/**
 * Copies the shared hint styles to the end of the document,
 * like an app bundle that loads them after the component styles.
 */
function loadHintStylesLast() {
  const rules = Array.from(document.styleSheets).flatMap((sheet) =>
    Array.from(sheet.cssRules).filter(
      (rule) =>
        rule instanceof CSSStyleRule && /^(:where\()?\.nvp__kbd-hints\)?$/.test(rule.selectorText),
    ),
  );
  const style = document.createElement("style");

  style.textContent = rules.map((rule) => rule.cssText).join("\n");
  document.head.append(style);

  return style;
}

module("Keyboard hints, styles loaded last", function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  let style: HTMLStyleElement | undefined;

  hooks.beforeEach(function () {
    style = loadHintStylesLast();
  });

  hooks.afterEach(function () {
    style?.remove();
  });

  test("the menu hint is under the menu", async function (assert) {
    assert.ok(style?.textContent?.includes("inset"), "the copied styles reset the position");

    await render(
      <template>
        <div style="padding: 10rem">
          <Menu as |menu|>
            <menu.Trigger>Actions</menu.Trigger>
            <menu.Content as |Items|>
              <Items.Item>One</Items.Item>
            </menu.Content>
          </Menu>
        </div>
      </template>,
    );

    await click(".nvp__menu__trigger");

    const content = find(".nvp__menu__content")?.getBoundingClientRect();
    const hint = find(".nvp__menu__kbd-hints")?.getBoundingClientRect();

    assert.strictEqual(Math.round(hint?.top ?? 0), Math.round(content?.bottom ?? -1));
    assert.true((hint?.left ?? 0) > (content?.left ?? 0), "inside the menu width");
  });

  test("the confirm step hints are on the step", async function (assert) {
    const noop = () => {};

    await render(
      <template>
        <div style="padding: 10rem">
          <InlineConfirmButton @onConfirm={{noop}}>Delete</InlineConfirmButton>
        </div>
      </template>,
    );

    await click(".nvp__inline-confirm-button__trigger");

    const step = find(".nvp__inline-confirm-button__confirm")?.getBoundingClientRect();
    const hint = find(".nvp__inline-confirm-button__kbd-hints")?.getBoundingClientRect();
    const tab = find(".nvp__inline-confirm-button__tab");

    assert.strictEqual(Math.round(hint?.top ?? 0), Math.round(step?.bottom ?? -1), "esc hint");
    assert.dom(tab).doesNotHaveStyle({ bottom: "auto" }, "the confirm tab is above the step");
    assert.dom(tab).hasStyle({ borderTopStyle: "solid" }, "the tab keeps its top border");
  });
});
