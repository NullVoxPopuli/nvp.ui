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
 * The `TileTree` renders each tile in a slot that it moves between its tiles.
 * The marker finds that slot during the render, so the tree can read the `@size`
 * before it splits a tile for this one.
 */
const marker = () => document.createTextNode("");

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
    {{askSize (slotOf here) @size}}
  {{/let}}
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
        @hasFooter={{has-block "footer"}}
      >
        <:default>{{yield}}</:default>
        <:footer>{{yield to="footer"}}</:footer>
      </Frame>
    </section>
  {{/let}}
</template>;
