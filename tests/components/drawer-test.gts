import { tracked } from "@glimmer/tracking";
import { click, find, render, settled, triggerKeyEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Button, Dialog, Drawer } from "#src/index.ts";

import { dragDrawer } from "ember-mobile-drawer/test-support";

import type { DrawerPlacement, DrawerSnapPoint } from "#src/index.ts";

const ROOT = ".nvp__drawer";
const TRAY = ".nvp__drawer .mobile-drawer__tray";
const PLACEMENTS: DrawerPlacement[] = ["top", "right", "bottom", "left"];
const SIZES: DrawerSnapPoint[] = [200, 400];

function element(selector: string) {
  const found = find(selector);

  if (!found) throw new Error(`Nothing matches ${selector}`);

  return found;
}

const box = (selector: string) => element(selector).getBoundingClientRect();

module("Drawer", function (hooks) {
  setupRenderingTest(hooks);

  test("opens as a modal, named by its title, with focus inside", async function (assert) {
    await render(
      <template>
        <Drawer as |d|>
          <button type="button" id="trigger" {{d.focusOnClose}} {{on "click" d.open}}>
            Filters
          </button>

          <d.Drawer @title="Filters">
            <:default>
              <p>Open: {{d.isOpen}}</p>
            </:default>

            <:footer>
              <Button>Done</Button>
            </:footer>
          </d.Drawer>
        </Drawer>
      </template>,
    );

    assert.dom(ROOT).hasAttribute("data-closed");
    assert.dom(".nvp__drawer__close").hasStyle({ visibility: "hidden" });

    await click("#trigger");

    assert.dom(ROOT).doesNotHaveAttribute("data-closed");
    assert.dom(ROOT).hasAttribute("role", "dialog");
    assert.dom(ROOT).hasAria("modal", "true");
    assert.dom(ROOT).hasAria("labelledby", element(".nvp__drawer__title").id);
    assert.dom(".nvp__drawer__title").hasTagName("h2");
    assert.dom(".nvp__drawer__title").hasText("Filters");
    assert.dom(".nvp__drawer__body").hasText("Open: true");
    assert.dom(".nvp__drawer__footer").hasText("Done");
    assert.dom(".nvp__drawer__close").hasAria("label", "Close");
    assert.dom(".nvp__drawer__close").isFocused("focus moves into the drawer");
    assert.dom("#trigger").hasAttribute("inert");
  });

  test("renders in an element that is not on the page yet, and opens later", async function (assert) {
    const detached = document.createElement("div");

    await render(
      <template>
        <div id="host"></div>
        {{#in-element detached}}
          <Drawer as |d|>
            <button type="button" id="trigger" {{on "click" d.open}}>Filters</button>
            <d.Drawer @title="Filters"><p>Content</p></d.Drawer>
          </Drawer>
        {{/in-element}}
      </template>,
    );

    element("#host").append(detached);
    await click("#trigger");

    assert.dom(ROOT).doesNotHaveAttribute("data-closed");
    assert.true(element(ROOT).matches(":popover-open"), "it is in the top layer");
  });

  test("the close button closes it, and focus goes back to the trigger", async function (assert) {
    const closed = () => assert.step("closed");

    await render(
      <template>
        <Drawer @onClose={{closed}} as |d|>
          <button type="button" id="trigger" {{d.focusOnClose}}>Trigger</button>
          <button type="button" id="other" {{on "click" d.open}}>Other</button>

          <d.Drawer @title="Settings" @closeLabel="Close settings" />
        </Drawer>
      </template>,
    );

    await click("#other");
    assert.dom(".nvp__drawer__close").hasAria("label", "Close settings");

    await click(".nvp__drawer__close");

    assert.dom(ROOT).hasAttribute("data-closed");
    assert.verifySteps(["closed"]);
    assert.dom("#trigger").isFocused("not the button that had the focus before");
  });

  test("Escape, the backdrop and the footer block close it", async function (assert) {
    const closed = () => assert.step("closed");

    await render(
      <template>
        <Drawer @onClose={{closed}} as |d|>
          <button type="button" id="trigger" {{on "click" d.open}}>Open</button>

          <d.Drawer @title="Settings">
            <:default>Body</:default>
            <:footer as |f|>
              <Button id="done" @onClick={{f.close}}>Done</Button>
            </:footer>
          </d.Drawer>
        </Drawer>
      </template>,
    );

    await click("#trigger");
    await triggerKeyEvent(".nvp__drawer__close", "keydown", "Escape");
    assert.dom(ROOT).hasAttribute("data-closed");
    assert.verifySteps(["closed"]);

    await click("#trigger");
    await click(".mobile-drawer__backdrop");
    assert.dom(ROOT).hasAttribute("data-closed");
    assert.verifySteps(["closed"]);

    await click("#trigger");
    await click("#done");
    assert.dom(ROOT).hasAttribute("data-closed");
    assert.verifySteps(["closed"]);
  });

  test("@open opens and closes it when the value changes", async function (assert) {
    class State {
      @tracked open = true;
    }

    const state = new State();

    await render(
      <template>
        <Drawer @open={{state.open}} as |d|>
          <d.Drawer @title="Settings">Body</d.Drawer>
        </Drawer>
      </template>,
    );

    assert.dom(ROOT).doesNotHaveAttribute("data-closed");
    assert.dom(".nvp__drawer__footer").doesNotExist("no footer block, no footer");

    state.open = false;
    await settled();
    assert.dom(ROOT).hasAttribute("data-closed");

    state.open = true;
    await settled();
    assert.dom(ROOT).doesNotHaveAttribute("data-closed");

    await click(".nvp__drawer__close");
    assert.dom(ROOT).hasAttribute("data-closed", "", "it keeps its own state too");
  });

  for (const placement of PLACEMENTS) {
    test(`${placement}: sits at its edge, and a swipe closes it`, async function (assert) {
      const closed = () => assert.step("closed");

      await render(
        <template>
          <Drawer @onClose={{closed}} as |d|>
            <button type="button" id="trigger" {{on "click" d.open}}>Open</button>

            <d.Drawer @title="Settings" @placement={{placement}}>
              <p>Body</p>
            </d.Drawer>
          </Drawer>
        </template>,
      );

      await click("#trigger");

      const tray = box(TRAY);
      const root = box(ROOT);

      assert.strictEqual(Math.round(tray[placement]), Math.round(root[placement]));
      assert.true(tray.width > 0);
      assert.true(tray.height > 0);

      await dragDrawer(ROOT, { distance: -60, velocity: -1200 });

      assert.dom(ROOT).hasAttribute("data-closed");
      assert.verifySteps(["closed"]);
    });
  }

  test("snap points: opens at the first, and a swipe or the grabber moves it", async function (assert) {
    await render(
      <template>
        <Drawer as |d|>
          <button type="button" id="trigger" {{on "click" d.open}}>Open</button>

          <d.Drawer @title="Log" @snapPoints={{SIZES}}>
            <div style="height: 1000px">Body</div>
          </d.Drawer>
        </Drawer>
      </template>,
    );

    const shown = () => Math.round(box(ROOT).bottom - box(TRAY).top);

    await click("#trigger");
    assert.strictEqual(shown(), 200);

    await dragDrawer(ROOT, { to: 2 });
    assert.strictEqual(shown(), 400);

    await click("button.nvp__drawer__grabber");
    assert.strictEqual(shown(), 200);

    await dragDrawer(ROOT, { to: 0 });
    assert.dom(ROOT).hasAttribute("data-closed");

    await click("#trigger");
    assert.strictEqual(shown(), 200, "a new open starts at the first one");
  });

  test("with one snap point, the grabber is not a button", async function (assert) {
    await render(
      <template>
        <Drawer @open={{true}} as |d|>
          <d.Drawer @title="Log">Body</d.Drawer>
        </Drawer>
      </template>,
    );

    assert.dom(".nvp__drawer__grabber").exists({ count: 1 });
    assert.dom("button.nvp__drawer__grabber").doesNotExist();
  });

  test("the close button is square, with the same space on three sides", async function (assert) {
    for (const placement of PLACEMENTS) {
      await render(
        <template>
          <Drawer @open={{true}} as |d|>
            <d.Drawer @title="Log" @placement={{placement}} @snapPoints={{SIZES}}>Body</d.Drawer>
          </Drawer>
        </template>,
      );

      const button = box(".nvp__drawer__close");
      const icon = box(".nvp__drawer__close svg");
      const bar = box(".nvp__drawer__title-bar");
      const space = Math.round(bar.right - button.right);

      assert.strictEqual(Math.round(button.width), Math.round(button.height), placement);
      assert.strictEqual(Math.round(button.top - bar.top), space, `${placement}: top`);
      assert.strictEqual(Math.round(bar.bottom - button.bottom), space, `${placement}: bottom`);
      assert.strictEqual(
        Math.round(icon.left - button.left),
        Math.round(button.right - icon.right),
        `${placement}: the icon is in the middle`,
      );
    }
  });

  test("it covers the viewport from inside a transformed element", async function (assert) {
    await render(
      <template>
        {{! template-lint-disable no-inline-styles }}
        <div style="width: 300px; height: 200px; overflow: hidden; transform: translateX(10px)">
          <Drawer @open={{true}} as |d|>
            <d.Drawer @title="Log">Body</d.Drawer>
          </Drawer>
        </div>
      </template>,
    );

    assert.strictEqual(Math.round(box(ROOT).width), document.documentElement.clientWidth);
    assert.strictEqual(Math.round(box(ROOT).height), window.innerHeight);
  });

  test("it opens in front of a dialog, and closes back to it", async function (assert) {
    await render(
      <template>
        <Dialog @open={{true}} as |dialog|>
          <dialog.Dialog @title="Outer">
            <Drawer as |d|>
              <button type="button" id="trigger" {{d.focusOnClose}} {{on "click" d.open}}>
                Open
              </button>

              <d.Drawer @title="Inner">Body</d.Drawer>
            </Drawer>
          </dialog.Dialog>
        </Dialog>
      </template>,
    );

    await click("#trigger");

    const { left, top, width, height } = box(".nvp__drawer__title");
    const front = document.elementFromPoint(left + width / 2, top + height / 2);

    assert.dom(front).hasClass("nvp__drawer__title");

    await click(".nvp__drawer__close");

    assert.dom(ROOT).hasAttribute("data-closed");
    assert.dom("dialog").hasAttribute("open");
    assert.dom("#trigger").isFocused();
  });

  test("--duration-scale changes the speed", async function (assert) {
    await render(
      <template>
        <Drawer as |d|>
          <button type="button" id="trigger" {{on "click" d.open}}>Open</button>
          <d.Drawer @title="Log" style="--duration-scale: 0">Body</d.Drawer>
        </Drawer>
      </template>,
    );

    const start = performance.now();

    await click("#trigger");
    await click(".nvp__drawer__close");

    assert.dom(ROOT).hasAttribute("data-closed");
    assert.true(performance.now() - start < 400, "both animations take only a few frames");
  });
});
