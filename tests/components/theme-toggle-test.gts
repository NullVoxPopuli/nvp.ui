import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { colorScheme, localPreference } from "ember-primitives/color-scheme";

import { ThemeToggle } from "#src/index.ts";

import { themeToggle } from "#src/test-support/index.ts";

/**
 * The toggle changes the scheme of the whole page and saves it in localStorage,
 * so each test puts back what was there before it.
 */
function setupRestoreColorScheme(hooks: NestedHooks) {
  let saved: string | null;
  let current: string | undefined;
  let style: string;

  hooks.beforeEach(() => {
    saved = localPreference.read();
    current = colorScheme.current;
    style = document.documentElement.style.getPropertyValue("color-scheme");
  });

  hooks.afterEach(() => {
    colorScheme.current = current;

    if (saved) {
      localPreference.update(saved);
    } else {
      localPreference.delete();
    }

    document.documentElement.style.setProperty("color-scheme", style);
  });
}

module("ThemeToggle | test helper", function (hooks) {
  setupRenderingTest(hooks);
  setupRestoreColorScheme(hooks);

  test("dark() and light() switch the theme, and current reads it", async function (assert) {
    colorScheme.update("light");

    await render(<template><ThemeToggle /></template>);

    const toggle = themeToggle();

    assert.strictEqual(toggle.current, "light");
    assert.true(toggle.isLight);

    await toggle.dark();

    assert.strictEqual(colorScheme.current, "dark", "the page is dark");
    assert.strictEqual(toggle.current, "dark");
    assert.true(toggle.isDark);
    assert.dom('[name="color-scheme"]').isChecked();

    await toggle.dark();

    assert.strictEqual(colorScheme.current, "dark", "dark() on a dark page keeps it dark");

    await toggle.light();

    assert.strictEqual(colorScheme.current, "light", "the page is light");
    assert.strictEqual(toggle.current, "light");
    assert.dom('[name="color-scheme"]').isNotChecked();
  });

  test("toggle() flips the theme each time", async function (assert) {
    colorScheme.update("dark");

    await render(<template><ThemeToggle /></template>);

    const toggle = themeToggle();

    assert.strictEqual(toggle.current, "dark");

    await toggle.toggle();
    assert.strictEqual(colorScheme.current, "light");

    await toggle.toggle();
    assert.strictEqual(colorScheme.current, "dark");
  });

  test("a selector picks the toggle inside that element", async function (assert) {
    colorScheme.update("light");

    await render(
      <template>
        <div class="first"><ThemeToggle /></div>
        <div class="second"><ThemeToggle /></div>
      </template>,
    );

    const second = themeToggle(".second");

    await second.dark();

    assert.strictEqual(colorScheme.current, "dark");
    assert.strictEqual(second.current, "dark");
    assert.strictEqual(themeToggle(".first").current, "dark", "both toggles show the page theme");
  });
});
