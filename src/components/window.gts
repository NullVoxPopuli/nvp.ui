import "./variables.css";
import "./focus.css";
import "./window.css";

import { uniqueId } from "@ember/helper";

import { DismissButton } from "./-private/dismiss-button.gts";
import { dragDialog } from "./-private/drag-dialog.ts";
import { resizeDialog } from "./-private/resize-dialog.ts";
import { windowStack } from "./-private/window-stack.ts";

import type { ResizeEdge } from "./-private/resize-dialog.ts";
import type { TOC } from "@ember/component/template-only";

export interface WindowSignature {
  /**
   * The native `<dialog>` element, shown without a backdrop.
   */
  Element: HTMLDialogElement;
  Args: {
    /**
     * The text of the heading in the title bar.
     *
     * The heading is the accessible name of the window.
     */
    title: string;

    /**
     * Called when the user clicks the close button,
     * or presses Escape with the focus in the window.
     * The caller removes the window.
     *
     * Without it, the window has no close button.
     */
    onClose?: () => void;

    /**
     * Accessible name of the close button. Default: `"Close"`.
     */
    closeLabel?: string;
  };
  Blocks: {
    /**
     * The body of the window. It scrolls when it is too tall for the viewport.
     */
    default: [];

    /**
     * Actions at the bottom of the window.
     *
     * Without this block, the window has no footer.
     */
    footer: [];
  };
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
 * A window that does not block the page.
 * Many windows can be open at the same time.
 *
 * The window is open while it renders, so wrap it in an `{{#if}}` or an `{{#each}}`.
 * It renders at the end of `<body>`, above the page.
 * A pointer drag on the title bar moves it, inside the viewport.
 * A pointer drag on an edge or a corner resizes it.
 * The window that last got the focus, or a click, is in front.
 */
export const Window: TOC<WindowSignature> = <template>
  {{#in-element (pageBody) insertBefore=null}}
    {{#let (uniqueId) as |titleId|}}
      <dialog
        class="nvp__window"
        aria-labelledby={{titleId}}
        {{windowStack @onClose}}
        ...attributes
      >
        <div class="nvp__window__title-bar" {{dragDialog}}>
          <h2 id={{titleId}} class="nvp__window__title">{{@title}}</h2>

          {{#if @onClose}}
            <DismissButton
              class="nvp__window__close"
              @label={{if @closeLabel @closeLabel "Close"}}
              @onClick={{@onClose}}
            />
          {{/if}}
        </div>

        <div class="nvp__window__body">
          {{yield}}
        </div>

        {{#if (has-block "footer")}}
          <div class="nvp__window__footer">
            {{yield to="footer"}}
          </div>
        {{/if}}

        {{#each EDGES as |edge|}}
          <div class="nvp__window__resize" data-edge={{edge}} {{resizeDialog edge}}></div>
        {{/each}}
      </dialog>
    {{/let}}
  {{/in-element}}
</template>;
