import { clearRender, render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { colorScheme, localPreference } from "ember-primitives/color-scheme";

import { Shell } from "#src/index.ts";

function bodyTheme() {
  const classes = document.body.classList;

  return ["theme-light", "theme-dark"].filter((name) => classes.contains(name));
}

module("Shell", function (hooks) {
  setupRenderingTest(hooks);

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
    document.body.classList.remove("theme-light", "theme-dark");
  });

  test("puts the theme class on <body>, follows the color scheme, and removes it when torn down", async function (assert) {
    colorScheme.update("dark");
    await settled();

    assert.deepEqual(bodyTheme(), [], "no class before the Shell renders");

    await render(
      <template>
        <Shell><p>content</p></Shell>
      </template>,
    );

    assert.dom("p").hasText("content");
    assert.deepEqual(bodyTheme(), ["theme-dark"]);

    colorScheme.update("light");
    await settled();

    assert.deepEqual(bodyTheme(), ["theme-light"]);

    await clearRender();

    assert.deepEqual(bodyTheme(), [], "the Shell removes its class");
  });
});
