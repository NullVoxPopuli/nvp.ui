import ArrowBackSvg from "@material-symbols/svg-600/outlined/arrow_back.svg";
import CodeSvg from "@material-symbols/svg-600/outlined/code.svg";
import { pascalCase } from "change-case";
import { pageTitle } from "ember-page-title";

import { Icon } from "#src/components/-private/icon.gts";
import { ExternalLink, Shell, ThemeToggle } from "#src/index.ts";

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
          <Icon @svg={{ArrowBackSvg}} />
          <span>&lt;{{pascalCase @model.demo.component}} /&gt;</span>
        </a>
        <h1>{{@model.demo.title}}</h1>
        <ExternalLink class="docs-demo-page__source" href={{sourceOf @model.demo.source}}>
          <Icon @svg={{CodeSvg}} />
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
