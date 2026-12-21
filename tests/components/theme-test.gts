import { htmlSafe } from "@ember/template";
import { find, findAll, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Theme } from "#src/components/theme.gts";
import { Button } from "#src/index.ts";

/**
 * Tokens of variables.css and of the components that set their own theme colors.
 */
const PROBES = [
  "--color-text",
  "--color-primary",
  "--color-secondary",
  "--color-danger",
  "--color-danger-text",
  "--color-disable-mix",
  "--color-page-background",
  "--border-color",
  "--button-color",
  "--button-hover-color-mix",
  "--button-pressed-color-mix",
  "--reason-background-color",
  "--header-background",
  "--aberration-color",
  "--aberration-accent-color",
  "--glitch-color",
  "--glitch-accent-color",
  "--sparkles-color",
  "--sparkles-accent-color",
  "--dialog-background",
  "--dialog-border-color",
  "--dialog-backdrop-color",
  "--window-background",
  "--window-border-color",
  "--window-title-bar-background",
  "--window-active-title-bar-background",
  "--search-field-background",
  "--search-field-border-color",
].map((token) => ({ token, style: htmlSafe(`color: var(${token})`) }));

const PROPERTIES = ["color", "backgroundColor", "borderTopColor"] as const;

/**
 * The computed colors of each token and of a default and a primary Button in `container`.
 */
function colorsIn(container: Element) {
  const colors: Record<string, string> = {};

  for (const probe of Array.from(container.querySelectorAll<HTMLElement>("[data-token]"))) {
    colors[probe.dataset["token"] ?? ""] = getComputedStyle(probe).color;
  }

  for (const button of Array.from(container.querySelectorAll<HTMLElement>(".nvp__button"))) {
    const style = getComputedStyle(button);

    for (const property of PROPERTIES) {
      colors[`${button.dataset["variant"]} button ${property}`] = style[property];
    }
  }

  return colors;
}

/**
 * The page with no theme class takes its scheme from `color-scheme`:
 * from the operating system through `color-scheme: light dark` on :root,
 * or from the ThemeToggle, which sets it on `<html>`.
 * A `color-scheme` on a container stands in for both.
 */
module("Theme", function (hooks) {
  setupRenderingTest(hooks);

  for (const scheme of ["light", "dark"] as const) {
    test(`with no theme class, a ${scheme} color-scheme has the colors of .theme-${scheme}`, async function (assert) {
      const themeClass = `theme-${scheme}`;
      const schemeStyle = htmlSafe(`color-scheme: ${scheme}`);

      await render(
        <template>
          <div class="with-class {{themeClass}}">
            {{#each PROBES as |probe|}}
              <span data-token={{probe.token}} style={{probe.style}}></span>
            {{/each}}
            <Button>Default</Button>
            <Button @variant="primary">Primary</Button>
          </div>
          <div class="no-class" style={{schemeStyle}}>
            {{#each PROBES as |probe|}}
              <span data-token={{probe.token}} style={{probe.style}}></span>
            {{/each}}
            <Button>Default</Button>
            <Button @variant="primary">Primary</Button>
          </div>
        </template>,
      );

      const withClass = find(".with-class");
      const noClass = find(".no-class");

      if (!withClass || !noClass) throw new Error("The containers did not render");

      assert.deepEqual(colorsIn(noClass), colorsIn(withClass));
    });
  }

  test("<Theme> sets the scheme with its class only", async function (assert) {
    await render(
      <template>
        <Theme @name="dark"><span data-token="--color-text">dark</span></Theme>
        <Theme @name="light"><span data-token="--color-text">light</span></Theme>
      </template>,
    );

    const [dark, light] = findAll(".theme-dark, .theme-light");

    if (!(dark instanceof HTMLElement) || !(light instanceof HTMLElement)) {
      throw new Error("The themes did not render");
    }

    assert.strictEqual(dark.getAttribute("style"), null, "no inline color-scheme");
    assert.strictEqual(getComputedStyle(dark).colorScheme, "dark");
    assert.strictEqual(getComputedStyle(dark).color, "rgb(255, 255, 255)");
    assert.strictEqual(getComputedStyle(light).colorScheme, "light");
    assert.strictEqual(getComputedStyle(light).color, "rgb(18, 18, 18)");
  });
});
