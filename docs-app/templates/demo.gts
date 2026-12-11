import { pascalCase } from "change-case";
import { pageTitle } from "ember-page-title";

import { ExternalLink, Shell, ThemeToggle } from "#src/index.ts";
import ArrowBackSvg from "~icons/material-symbols/arrow-back-outline";
import CodeSvg from "~icons/material-symbols/code-outline";

import type { DemoModel } from "../routes/demo.ts";
import type { TOC } from "@ember/component/template-only";

function removeLoader() {
  requestAnimationFrame(() => {
    document.querySelector("#kolay__loading")?.remove();
  });
}

const sourceOf = (path: string) => `https://github.com/NullVoxPopuli/nvp.ui/blob/main/${path}`;

/**
 * A demo page has no docs sidebar, so the demo gets the whole screen.
 */
export default <template>
  {{pageTitle @model.demo.title " | " (pascalCase @model.demo.component) " | nvp.ui"}}

  <Shell>
    <div class="docs-demo-page">
      <header class="docs-demo-page__header">
        <a class="docs-demo-page__back" href={{@model.demo.docs}}>
          <ArrowBackSvg aria-hidden="true" />
          <span>&lt;{{pascalCase @model.demo.component}} /&gt;</span>
        </a>
        <h1>{{@model.demo.title}}</h1>
        <ExternalLink class="docs-demo-page__source" href={{sourceOf @model.demo.source}}>
          <CodeSvg aria-hidden="true" />
          Code
        </ExternalLink>
        <ThemeToggle />
      </header>

      <main class="docs-demo-page__main">
        <@model.Demo />
      </main>
    </div>
  </Shell>

  {{(removeLoader)}}
</template> satisfies TOC<{ Args: { model: DemoModel } }>;
