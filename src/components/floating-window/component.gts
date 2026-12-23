import { uniqueId } from "@ember/helper";

import { dragDialog } from "../-private/drag-dialog.ts";
import { Frame } from "../-private/window-frame.gts";
import { windowStack } from "../-private/window-stack.ts";
import { resizeDialog } from "./resize.ts";

import type { WindowFrameArgs, WindowFrameBlocks } from "../-private/window-frame.gts";
import type { ResizeEdge } from "./resize.ts";
import type { TOC } from "@ember/component/template-only";

export interface FloatingWindowSignature {
  /**
   * The `<dialog>` element. It is not modal.
   */
  Element: HTMLDialogElement;
  Args: WindowFrameArgs;
  Blocks: WindowFrameBlocks;
}

/**
 * The windows render at the end of `<body>`.
 * Inside the page, a parent with a `transform`, a `filter` or `contain`
 * would hold the fixed window in its own box, and a parent with a
 * `z-index` would keep it under the rest of the page.
 */
const pageBody = () => document.body;

/**
 * The corners come last, so that they are above the edges where the two meet.
 */
const EDGES: ResizeEdge[] = [
  "top",
  "right",
  "bottom",
  "left",
  "top left",
  "top right",
  "bottom right",
  "bottom left",
];

/**
 * A non-modal window that floats over the page. The user can move and resize it.
 *
 * It is open while it renders, so wrap it in an `{{#if}}` or an `{{#each}}`.
 * It always renders at the end of `<body>`.
 *
 * For windows side by side in the page, use a `TileTree`.
 */
export const FloatingWindow: TOC<FloatingWindowSignature> = <template>
  {{#in-element (pageBody) insertBefore=null}}
    {{#let (uniqueId) as |titleId|}}
      <dialog
        class="nvp__window"
        aria-labelledby={{unless (eq @decorations false) titleId}}
        aria-label={{if (eq @decorations false) @title}}
        {{windowStack @onClose}}
        ...attributes
      >
        <Frame
          @title={{@title}}
          @titleId={{titleId}}
          @decorations={{@decorations}}
          @onClose={{@onClose}}
          @closeLabel={{@closeLabel}}
          @moveWith={{dragDialog}}
          @hasFooter={{has-block "footer"}}
        >
          <:default>{{yield}}</:default>
          <:footer>{{yield to="footer"}}</:footer>
        </Frame>

        {{#each EDGES as |edge|}}
          <div class="nvp__window__resize" data-edge={{edge}} {{resizeDialog edge}}></div>
        {{/each}}
      </dialog>
    {{/let}}
  {{/in-element}}
</template>;
