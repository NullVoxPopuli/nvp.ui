import { uniqueId } from "@ember/helper";

import { Frame } from "../-private/window-frame.gts";
import { windowStack } from "../-private/window-stack.ts";
import { askSize, slotOf } from "../-private/window-tiles.ts";
import { dragTile } from "./drag-tile.ts";

import type { WindowFrameArgs, WindowFrameBlocks } from "../-private/window-frame.gts";
import type { TOC } from "@ember/component/template-only";

export interface TileSignature {
  /**
   * The `<section>` element, a region of the page.
   */
  Element: HTMLElement;
  Args: WindowFrameArgs & {
    /**
     * The part of a new split that this tile asks for, in percent.
     * The tile asks when it opens and when a drag moves it to a new place.
     * The other half of the split gets the rest.
     *
     * Without it, the two halves of a new split are the same size.
     */
    size?: number;
  };
  Blocks: WindowFrameBlocks;
}

/**
 * The marker stays where the tile renders, and finds the slot that the `TileTree` made for it.
 */
const marker = () => document.createTextNode("");

const TileSection: TOC<{
  Element: HTMLElement;
  Args: WindowFrameArgs & { hasFooter: boolean };
  Blocks: WindowFrameBlocks;
}> = <template>
  {{#let (uniqueId) as |titleId|}}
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
        @moveWith={{dragTile}}
        @hasFooter={{@hasFooter}}
      >
        <:default>{{yield}}</:default>
        <:footer>{{yield to="footer"}}</:footer>
      </Frame>
    </section>
  {{/let}}
</template>;

/**
 * A window that fills a tile of a `TileTree`.
 * It is a `<section>`, a region of the page, so it does not take the focus when it renders.
 *
 * A drag on the title bar moves it to another tile.
 * Without decorations, a drag on the strip at the top does the same.
 * Outside a `TileTree`, it renders in place.
 */
export const Tile: TOC<TileSignature> = <template>
  {{#let (marker) as |here|}}
    {{here}}
    {{#let (slotOf here) as |slot|}}
      {{askSize slot @size}}
      {{#if slot}}
        {{#in-element slot insertBefore=null}}
          <TileSection
            @title={{@title}}
            @decorations={{@decorations}}
            @onClose={{@onClose}}
            @closeLabel={{@closeLabel}}
            @hasFooter={{has-block "footer"}}
            ...attributes
          >
            <:default>{{yield}}</:default>
            <:footer>{{yield to="footer"}}</:footer>
          </TileSection>
        {{/in-element}}
      {{else}}
        <TileSection
          @title={{@title}}
          @decorations={{@decorations}}
          @onClose={{@onClose}}
          @closeLabel={{@closeLabel}}
          @hasFooter={{has-block "footer"}}
          ...attributes
        >
          <:default>{{yield}}</:default>
          <:footer>{{yield to="footer"}}</:footer>
        </TileSection>
      {{/if}}
    {{/let}}
  {{/let}}
</template>;
