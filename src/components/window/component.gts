import "../variables.css";
import "../focus.css";
import "./styles.css";

import { uniqueId } from "@ember/helper";

import { DismissButton } from "../-private/dismiss-button.gts";
import { dragDialog } from "../-private/drag-dialog.ts";
import { askSize, slotOf } from "../-private/window-tiles.ts";
import { dragTile } from "./drag-tile.ts";
import { resizeDialog } from "./resize.ts";
import { windowStack } from "./stack.ts";

import type { ResizeEdge } from "./resize.ts";
import type { TOC } from "@ember/component/template-only";

export interface WindowSignature {
  /**
   * A `<dialog>`, shown without a backdrop.
   * Inside a `WindowContainer`, a `<section>`.
   */
  Element: HTMLElement;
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

    /**
     * Set to `false` for a window with no title bar, such as a command palette.
     * The window then has no close button.
     * A thin strip at the top shows on hover, and a drag on it moves the window.
     * The `@title` is still its accessible name, and Escape still calls `@onClose`.
     *
     * Default: `true`.
     */
    decorations?: boolean;

    /**
     * Inside a `WindowContainer`: the part of a new split that this window asks for,
     * in percent. The window asks when it opens and when a drag moves it to a new tile.
     * The other half of the split gets the rest.
     *
     * Without it, the two halves of a new split are the same size.
     * Outside a container, it does nothing.
     */
    size?: number;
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
 * The marker stays where the window renders.
 * Inside a `WindowContainer`, it finds the slot of the tile.
 */
const marker = () => document.createTextNode("");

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
 * What a floating window and a tiled window have inside.
 */
const Frame: TOC<{
  Args: {
    title: string;
    titleId: string;
    decorations: boolean | undefined;
    onClose: (() => void) | undefined;
    closeLabel: string | undefined;
    tiled: boolean;
    hasFooter: boolean;
  };
  Blocks: { default: []; footer: [] };
}> = <template>
  {{#if (eq @decorations false)}}
    <div class="nvp__window__drag-strip" aria-hidden="true" {{dragDialog}} {{dragTile}}></div>
  {{else}}
    <div class="nvp__window__title-bar" {{dragDialog}} {{dragTile}}>
      <h2 id={{@titleId}} class="nvp__window__title">{{@title}}</h2>

      {{#if @onClose}}
        <DismissButton
          class="nvp__window__close"
          @label={{if @closeLabel @closeLabel "Close"}}
          @onClick={{@onClose}}
        />
      {{/if}}
    </div>
  {{/if}}

  <div class="nvp__window__body">
    {{yield}}
  </div>

  {{#if @hasFooter}}
    <div class="nvp__window__footer">
      {{yield to="footer"}}
    </div>
  {{/if}}

  {{#unless @tiled}}
    {{#each EDGES as |edge|}}
      <div class="nvp__window__resize" data-edge={{edge}} {{resizeDialog edge}}></div>
    {{/each}}
  {{/unless}}
</template>;

/**
 * A window that does not block the page.
 * Many windows can be open at the same time.
 *
 * The window is open while it renders, so wrap it in an `{{#if}}` or an `{{#each}}`.
 * It renders at the end of `<body>`, above the page.
 * A pointer drag on the title bar moves it, inside the viewport.
 * A pointer drag on an edge or a corner resizes it.
 * The window that last got the focus, or a click, is in front.
 *
 * Inside a `WindowContainer`, the window fills its tile and does not float.
 * It is a `<section>`, a region of the page, not a `<dialog>`.
 * A drag on the title bar moves it to another tile.
 * Without decorations, a drag on the strip at the top does the same.
 */
export const Window: TOC<WindowSignature> = <template>
  {{#let (marker) as |here|}}
    {{here}}
    {{#let (slotOf here) as |slot|}}
      {{askSize slot @size}}
      {{#in-element (if slot slot (pageBody)) insertBefore=null}}
        {{#let (uniqueId) as |titleId|}}
          {{#if slot}}
            <section
              class="nvp__window"
              aria-labelledby={{unless (eq @decorations false) titleId}}
              aria-label={{if (eq @decorations false) @title}}
              data-tiled
              {{windowStack @onClose}}
              ...attributes
            >
              <Frame
                @title={{@title}}
                @titleId={{titleId}}
                @decorations={{@decorations}}
                @onClose={{@onClose}}
                @closeLabel={{@closeLabel}}
                @tiled={{true}}
                @hasFooter={{has-block "footer"}}
              >
                <:default>{{yield}}</:default>
                <:footer>{{yield to="footer"}}</:footer>
              </Frame>
            </section>
          {{else}}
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
                @tiled={{false}}
                @hasFooter={{has-block "footer"}}
              >
                <:default>{{yield}}</:default>
                <:footer>{{yield to="footer"}}</:footer>
              </Frame>
            </dialog>
          {{/if}}
        {{/let}}
      {{/in-element}}
    {{/let}}
  {{/let}}
</template>;
