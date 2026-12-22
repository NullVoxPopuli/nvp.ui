import { click, render, triggerKeyEvent } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { Menu } from "#src/index.ts";

module("Menu", function (hooks) {
  setupRenderingTest(hooks);

  test("renders a trigger button", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Actions</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>One</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    assert.dom(".nvp__menu__trigger").exists();
    assert.dom(".nvp__menu__trigger").hasText("Actions");
  });

  test("the trigger ends with a caret that screen readers skip", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Actions</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>One</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    assert.dom(".nvp__menu__trigger > .nvp__menu__caret:last-child").exists();
    assert.dom(".nvp__menu__caret").hasAttribute("aria-hidden", "true");
    assert.dom(".nvp__menu__trigger").hasAttribute("aria-expanded", "false");

    await click(".nvp__menu__trigger");

    assert.dom(".nvp__menu__trigger").hasAttribute("aria-expanded", "true");
  });

  test("opens content on trigger click", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>Item 1</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    assert.dom(".nvp__menu__content").doesNotExist();

    await click(".nvp__menu__trigger");

    assert.dom(".nvp__menu__content").exists();
    assert.dom(".nvp__menu__item").hasText("Item 1");
  });

  test("content is a styled, elevated surface", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>Item 1</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");

    assert.dom(".nvp__menu__content").hasClass("surface");
    assert.dom(".nvp__menu__content").hasClass("elevation-xl");
    assert.dom(".nvp__menu__content").hasAttribute("role", "menu");
    assert.dom(".nvp__menu__item").hasAttribute("role", "menuitem");
  });

  test("renders keyboard hints when open", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>Item 1</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");

    assert.dom(".nvp__menu__kbd-hints").exists();
    assert.dom(".nvp__menu__kbd-hints kbd").exists({ count: 1 });
  });

  test("renders items, link items, and separators", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Menu</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>Action</Items.Item>
            <Items.Separator />
            <Items.LinkItem @href="/settings">Settings</Items.LinkItem>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");

    assert.dom(".nvp__menu__item").exists();
    assert.dom(".nvp__menu__separator").exists();
    assert.dom(".nvp__menu__link-item").exists();
    assert.dom(".nvp__menu__link-item").hasText("Settings");
  });

  test("applies variant to trigger", async function (assert) {
    await render(
      <template>
        <Menu @variant="primary" as |menu|>
          <menu.Trigger>Primary</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>Item</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    assert.dom(".nvp__menu__trigger").hasAttribute("data-variant", "primary");
  });

  test("closes on Escape", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>Item 1</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");
    assert.dom(".nvp__menu__content").exists();

    await triggerKeyEvent(".nvp__menu__content", "keydown", "Escape");
    assert.dom(".nvp__menu__content").doesNotExist();
  });

  test("@variant=bare marks the trigger", async function (assert) {
    await render(
      <template>
        <Menu @variant="bare" as |menu|>
          <menu.Trigger>Accounts</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>One</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    assert.dom(".nvp__menu__trigger").hasAttribute("data-variant", "bare");
  });

  test("the keyboard hints sit under the content, in the top layer", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item>Item 1</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");

    const content = document.querySelector(".nvp__menu__content");
    const hints = document.querySelector(".nvp__menu__kbd-hints");

    if (!content || !hints) throw new Error("The menu is not open");

    assert.true(content.matches(":popover-open"), "the content is open in the top layer");
    assert.true(hints.matches(":popover-open"), "the hints are open in the top layer");
    assert.strictEqual(
      Math.round(hints.getBoundingClientRect().top),
      Math.round(content.getBoundingClientRect().bottom),
      "the hints anchor to the bottom edge of the content",
    );
  });

  test("LinkItem renders an anchor with the given href", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.LinkItem @href="/somewhere">Somewhere</Items.LinkItem>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");

    assert.dom("a.nvp__menu__link-item").hasAttribute("href", "/somewhere");
    assert.dom("a.nvp__menu__link-item").hasText("Somewhere");
  });

  test("the trigger modifier makes any button the trigger", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <button type="button" class="custom-trigger" {{menu.trigger}}>Open</button>
          <menu.Content as |Items|>
            <Items.Item>Item 1</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    assert.dom(".custom-trigger").hasAttribute("aria-haspopup", "menu");
    assert.dom(".custom-trigger").hasAttribute("aria-expanded", "false");
    assert.dom(".custom-trigger").doesNotHaveClass("nvp__menu__trigger");

    await click(".custom-trigger");

    assert.dom(".custom-trigger").hasAttribute("aria-expanded", "true");
    assert.dom(".nvp__menu__item").hasText("Item 1");
  });

  test("a disabled Item is announced as disabled and does not run", async function (assert) {
    const select = () => assert.step("select");

    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.Item @onSelect={{select}} @disabled={{true}}>Delete</Items.Item>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");

    assert.dom(".nvp__menu__item").hasAttribute("aria-disabled", "true");

    await click(".nvp__menu__item");

    assert.verifySteps([]);
    assert.dom(".nvp__menu__content").exists("the menu stays open");
  });

  test("a disabled LinkItem has no link", async function (assert) {
    await render(
      <template>
        <Menu as |menu|>
          <menu.Trigger>Open</menu.Trigger>
          <menu.Content as |Items|>
            <Items.LinkItem @href="/somewhere" @disabled={{true}}>Somewhere</Items.LinkItem>
          </menu.Content>
        </Menu>
      </template>,
    );

    await click(".nvp__menu__trigger");

    assert.dom("a.nvp__menu__link-item").doesNotExist();
    assert.dom("button.nvp__menu__link-item").hasAttribute("aria-disabled", "true");
  });
});
