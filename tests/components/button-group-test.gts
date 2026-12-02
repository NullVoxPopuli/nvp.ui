import { click, find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { cell } from "ember-resources";

import { Button, ButtonGroup, Menu, ToggleButton } from "#src/index.ts";

function styleOf(selector: string) {
  const element = find(selector);

  if (!element) throw new Error(`${selector} not found`);

  return getComputedStyle(element);
}

function corners(selector: string) {
  const style = styleOf(selector);

  return {
    topLeft: style.borderTopLeftRadius,
    topRight: style.borderTopRightRadius,
    bottomLeft: style.borderBottomLeftRadius,
    bottomRight: style.borderBottomRightRadius,
    marginLeft: style.marginLeft,
    marginTop: style.marginTop,
  };
}

const ROUND = "4px";
const SQUARE = "0px";

module("ButtonGroup", function (hooks) {
  setupRenderingTest(hooks);

  test("is a group with the name from aria-label", async function (assert) {
    await render(
      <template>
        <ButtonGroup aria-label="Text style">
          <Button>Bold</Button>
          <Button>Italic</Button>
        </ButtonGroup>
      </template>,
    );

    assert.dom(".nvp__button-group").hasAttribute("role", "group");
    assert.dom(".nvp__button-group").hasAttribute("aria-label", "Text style");
    assert.dom(".nvp__button-group").hasAttribute("data-orientation", "horizontal");
    assert.dom(".nvp__button-group .nvp__button").exists({ count: 2 });
  });

  test("only the outer corners are round, and neighbors share one border", async function (assert) {
    await render(
      <template>
        <ButtonGroup aria-label="Size">
          <Button data-test="first">S</Button>
          <Button data-test="middle">M</Button>
          <Button data-test="last">L</Button>
        </ButtonGroup>
      </template>,
    );

    assert.deepEqual(corners('[data-test="first"]'), {
      topLeft: ROUND,
      topRight: SQUARE,
      bottomLeft: ROUND,
      bottomRight: SQUARE,
      marginLeft: "0px",
      marginTop: "0px",
    });
    assert.deepEqual(corners('[data-test="middle"]'), {
      topLeft: SQUARE,
      topRight: SQUARE,
      bottomLeft: SQUARE,
      bottomRight: SQUARE,
      marginLeft: "-1px",
      marginTop: "0px",
    });
    assert.deepEqual(corners('[data-test="last"]'), {
      topLeft: SQUARE,
      topRight: ROUND,
      bottomLeft: SQUARE,
      bottomRight: ROUND,
      marginLeft: "-1px",
      marginTop: "0px",
    });
  });

  test("vertical groups join the buttons from top to bottom", async function (assert) {
    await render(
      <template>
        <ButtonGroup @orientation="vertical" aria-label="Zoom">
          <Button data-test="first">+</Button>
          <Button data-test="last">-</Button>
        </ButtonGroup>
      </template>,
    );

    assert.dom(".nvp__button-group").hasAttribute("data-orientation", "vertical");
    assert.deepEqual(corners('[data-test="first"]'), {
      topLeft: ROUND,
      topRight: ROUND,
      bottomLeft: SQUARE,
      bottomRight: SQUARE,
      marginLeft: "0px",
      marginTop: "0px",
    });
    assert.deepEqual(corners('[data-test="last"]'), {
      topLeft: SQUARE,
      topRight: SQUARE,
      bottomLeft: ROUND,
      bottomRight: ROUND,
      marginLeft: "0px",
      marginTop: "-1px",
    });
  });

  test("an open Menu after its trigger does not change the corners of the trigger", async function (assert) {
    await render(
      <template>
        <ButtonGroup aria-label="Save">
          <Button data-test="save">Save</Button>
          <Menu as |menu|>
            <menu.Trigger data-test="more">More</menu.Trigger>
            <menu.Content as |Items|>
              <Items.Item>Save as</Items.Item>
            </menu.Content>
          </Menu>
        </ButtonGroup>
      </template>,
    );

    const closed = corners('[data-test="more"]');

    assert.strictEqual(closed.topLeft, SQUARE);
    assert.strictEqual(closed.topRight, ROUND);

    await click('[data-test="more"]');

    assert.dom(".nvp__button-group .nvp__menu__content").exists("the content is in the group");
    assert.deepEqual(corners('[data-test="more"]'), closed);
    assert.strictEqual(corners('[data-test="save"]').topRight, SQUARE);
  });

  test("a pressed ToggleButton looks pushed in", async function (assert) {
    const view = cell("week");
    const show = (value: string) => () => (view.current = value);
    const is = (a: string, b: string) => a === b;

    await render(
      <template>
        <ButtonGroup aria-label="Calendar view">
          <ToggleButton
            data-test="day"
            @pressed={{is view.current "day"}}
            @onClick={{show "day"}}
          >Day</ToggleButton>
          <ToggleButton
            data-test="week"
            @pressed={{is view.current "week"}}
            @onClick={{show "week"}}
          >Week</ToggleButton>
        </ButtonGroup>
      </template>,
    );

    assert.dom('[data-test="week"]').hasAttribute("aria-pressed", "true");
    assert.dom('[data-test="day"]').hasAttribute("aria-pressed", "false");
    assert.true(styleOf('[data-test="week"]').boxShadow.includes("inset"));
    assert.false(styleOf('[data-test="day"]').boxShadow.includes("inset"));

    await click('[data-test="day"]');

    assert.dom('[data-test="day"]').hasAttribute("aria-pressed", "true");
    assert.dom('[data-test="week"]').hasAttribute("aria-pressed", "false");
  });

  test("a disabled member stays in the group and does not call @onClick", async function (assert) {
    const undo = () => assert.step("undo");
    const redo = () => assert.step("redo");

    await render(
      <template>
        <ButtonGroup aria-label="History">
          <Button data-test="undo" @onClick={{undo}}>Undo</Button>
          <Button data-test="redo" @onClick={{redo}} @disabled="Nothing to redo">Redo</Button>
        </ButtonGroup>
      </template>,
    );

    assert.dom('[data-test="redo"]').hasAttribute("aria-disabled");
    assert.strictEqual(corners('[data-test="redo"]').topRight, ROUND);

    await click('[data-test="redo"]');
    await click('[data-test="undo"]');

    assert.verifySteps(["undo"]);
  });
});
