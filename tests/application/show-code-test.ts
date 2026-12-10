import {
  click,
  currentURL,
  find,
  findAll,
  focus,
  triggerKeyEvent,
  visit,
  waitFor,
} from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupApplicationTest } from "ember-qunit";

const PAGE = "/Docs/5-actions/button";
const TOGGLE = "a.docs-show-code";
const SWITCH = ".docs-code-toggle [role=switch]";

function isVisible(selector: string) {
  return findAll(selector).map((element) => element.checkVisibility());
}

module("Application | Show code", function (hooks) {
  setupApplicationTest(hooks);

  test("each demo has its own collapsed code", async function (assert) {
    await visit(PAGE);
    await waitFor(".docs-code");

    const demos = findAll(".repl-sdk__demo");

    assert.true(demos.length > 0, "the page has demos");
    assert.deepEqual(
      demos.map((demo) => demo.nextElementSibling?.matches("details.docs-code")),
      demos.map(() => true),
      "every demo is followed by its code",
    );
    assert.deepEqual(
      isVisible(".docs-code .repl-sdk__snippet"),
      demos.map(() => false),
    );

    await click(".docs-code > summary");

    assert.deepEqual(
      isVisible(".docs-code .repl-sdk__snippet"),
      demos.map((_, i) => i === 0),
      "only the expanded demo shows its code",
    );
  });

  test("the header link shows and hides all code", async function (assert) {
    await visit(PAGE);
    await waitFor(".docs-code");

    const count = findAll(".docs-code").length;

    assert.dom(TOGGLE).hasText("Show code");

    await click(TOGGLE);

    assert.strictEqual(currentURL(), `${PAGE}?code=1`);
    assert.dom(TOGGLE).hasText("Hide code");
    assert.deepEqual(isVisible(".docs-code .repl-sdk__snippet"), Array(count).fill(true));
    assert.deepEqual(isVisible(".docs-code > summary"), Array(count).fill(false));

    await click(TOGGLE);

    assert.strictEqual(currentURL(), `${PAGE}?code=0`);
    assert.dom(TOGGLE).hasText("Show code");
    assert.deepEqual(isVisible(".docs-code .repl-sdk__snippet"), Array(count).fill(false));
  });

  test("the phone header switch shows and hides all code", async function (assert) {
    await visit(PAGE);
    await waitFor(".docs-code");

    const count = findAll(".docs-code").length;

    assert.dom(SWITCH).isNotChecked();

    await click(SWITCH);

    assert.strictEqual(currentURL(), `${PAGE}?code=1`);
    assert.dom(SWITCH).isChecked();
    assert.deepEqual(isVisible(".docs-code .repl-sdk__snippet"), Array(count).fill(true));

    await click(SWITCH);

    assert.strictEqual(currentURL(), `${PAGE}?code=0`);
    assert.dom(SWITCH).isNotChecked();
    assert.deepEqual(isVisible(".docs-code .repl-sdk__snippet"), Array(count).fill(false));
  });

  test("a shared ?code=1 link opens with all code shown", async function (assert) {
    await visit(`${PAGE}?code=1`);
    await waitFor(".docs-code");

    assert.dom(TOGGLE).hasText("Hide code");
    assert.deepEqual(
      isVisible(".docs-code .repl-sdk__snippet"),
      findAll(".docs-code").map(() => true),
    );
  });

  test("Tab moves past a collapsed demo's code", async function (assert) {
    await visit(PAGE);
    await waitFor(".docs-code");

    const summary = find(".docs-code > summary");

    await focus(".docs-code > summary");
    await triggerKeyEvent(".docs-code > summary", "keydown", "Tab");

    const focused = document.activeElement;

    assert.notStrictEqual(focused, summary, "focus left the summary");
    assert.true(focused?.checkVisibility(), "focus is on a visible element");
  });
});
