import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "ember-qunit";

import { GitHubButton } from "#src/index.ts";

module("GitHubButton", function (hooks) {
  setupRenderingTest(hooks);

  test("an org/repo name links to github.com", async function (assert) {
    await render(<template><GitHubButton @repo="NullVoxPopuli/nvp.ui" /></template>);

    assert.dom("a").hasAttribute("href", "https://github.com/NullVoxPopuli/nvp.ui");
    assert.dom("a").hasAttribute("target", "_blank");
    assert.dom("a").hasAttribute("rel", "noreferrer noopener");
    assert.dom("a").hasClass("nvp__button");
    assert.dom("a").hasText("GitHub");
    assert.dom("a svg").hasAttribute("aria-hidden", "true");
  });

  test("slashes around the name are removed", async function (assert) {
    await render(<template><GitHubButton @repo="/NullVoxPopuli/nvp.ui/" /></template>);

    assert.dom("a").hasAttribute("href", "https://github.com/NullVoxPopuli/nvp.ui");
  });

  test("a full URL is used as it is", async function (assert) {
    await render(
      <template>
        <GitHubButton @repo="https://github.com/NullVoxPopuli/nvp.ui/issues" />
        <GitHubButton @repo="http://github.example.com/team/app" />
      </template>,
    );

    assert
      .dom("a:nth-of-type(1)")
      .hasAttribute("href", "https://github.com/NullVoxPopuli/nvp.ui/issues");
    assert.dom("a:nth-of-type(2)").hasAttribute("href", "http://github.example.com/team/app");
  });

  test("the block replaces the text", async function (assert) {
    await render(
      <template>
        <GitHubButton @repo="NullVoxPopuli/nvp.ui">Source code</GitHubButton>
      </template>,
    );

    assert.dom("a").hasText("Source code");
  });
});
