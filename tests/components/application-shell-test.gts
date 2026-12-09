import { find, render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { ApplicationShell, applicationShellScrollElement } from "#src/index.ts";

function element(selector: string): HTMLElement {
  const found = find(selector);

  if (!(found instanceof HTMLElement)) throw new Error(`Nothing matches ${selector}`);

  return found;
}

function touch(target: Element, type: string, x: number, y: number) {
  target.dispatchEvent(
    new PointerEvent(type, {
      bubbles: true,
      cancelable: true,
      pointerId: 1,
      pointerType: "touch",
      clientX: x,
      clientY: y,
    }),
  );
}

function nextFrame() {
  return new Promise((resolve) => setTimeout(resolve, 16));
}

/**
 * Swipes to the right, from `fromEdge` pixels right of the shell's left edge.
 *
 * ember-mobile-menu measures the edge zone in client pixels.
 * The test container is scaled, so the distances here are client pixels too.
 */
async function swipeRight(fromEdge: number) {
  const target = element("main");
  const shell = element(".mobile-menu-wrapper").getBoundingClientRect();
  const startX = shell.left + fromEdge;
  const y = shell.top + shell.height / 2;

  touch(target, "pointerdown", startX, y);

  for (let i = 1; i <= 10; i++) {
    await nextFrame();
    touch(target, "pointermove", startX + i * 15, y);
  }

  touch(target, "pointerup", startX + 150, y);

  await settled();
}

module("ApplicationShell", function (hooks) {
  setupRenderingTest(hooks);

  test("a swipe from 20px off the left edge opens the menu", async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 600px">
          <ApplicationShell>
            <:nav><a href="#home">Home</a></:nav>
            <:default><p>Page</p></:default>
          </ApplicationShell>
        </div>
      </template>,
    );

    assert.dom(".mobile-menu--open").doesNotExist();

    await swipeRight(20);

    assert.dom(".mobile-menu--open").exists();
  });

  test("a swipe that starts in the content does not open the menu", async function (assert) {
    await render(
      <template>
        <div style="width: 400px; height: 600px">
          <ApplicationShell>
            <:nav><a href="#home">Home</a></:nav>
            <:default><p>Page</p></:default>
          </ApplicationShell>
        </div>
      </template>,
    );

    await swipeRight(30);

    assert.dom(".mobile-menu--open").doesNotExist();
  });

  test("applicationShellScrollElement is the pane that scrolls", async function (assert) {
    await render(
      <template>
        <div style="height: 300px;">
          <ApplicationShell>
            <div style="height: 3000px;">tall content</div>
          </ApplicationShell>
        </div>
      </template>,
    );

    const pane = applicationShellScrollElement();

    assert.ok(pane, "the pane exists");
    assert.strictEqual(element("main").closest(".mobile-menu-wrapper__content"), pane);

    pane?.scrollTo(0, 500);

    assert.true((pane?.scrollTop ?? 0) > 0, "the pane scrolls");
  });
});
