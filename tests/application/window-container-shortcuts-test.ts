import { click, findAll, triggerEvent, visit, waitFor } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupApplicationTest } from "ember-qunit";

const PAGE = "/Docs/3-layout/window-container";

const notesIn = (title: string) => `.keys-demo textarea[aria-label="Notes in ${title}"]`;

module("Application | Window container shortcuts", function (hooks) {
  setupApplicationTest(hooks);

  hooks.afterEach(() => localStorage.removeItem("nvp.ui/keyboard-layout"));

  test("the demo shows the hints, and its windows take the shortcuts", async function (assert) {
    await visit(PAGE);
    await waitFor(".keys-demo .nvp__window");

    assert.deepEqual(
      findAll(".nvp__window-shortcut-hints dt").map((term) => term.textContent?.trim()),
      ["Direction", "Focus", "Move", "Rotate"],
    );

    await click(notesIn("One"));
    await triggerEvent(notesIn("One"), "keydown", { code: "KeyL", key: "l", altKey: true });

    assert.dom(notesIn("Two")).isFocused();
  });
});
