import { uniqueId } from "@ember/helper";

import { Frame } from "../-private/window-frame.gts";
import { windowStack } from "../-private/window-stack.ts";
import { askSize, placeOf, slotOf } from "../-private/window-tiles.ts";
import { dragTile } from "./drag-tile.ts";

import type { WindowFrameArgs, WindowFrameBlocks } from "../-private/window-frame.gts";
import type { TOC } from "@ember/component/template-only";

export interface TileSignature {
  /**
   * The `<section>` element.
   */
  Element: HTMLElement;
  Args: WindowFrameArgs & {
    /**
     * The size to ask for in a new split, in percent. The other half gets the rest.
     * It applies when the tile opens or moves. Default: half.
     */
    size?: number;

    /**
     * The minimum width in pixels, such as `"240px"`.
     * Default: 10% of the split.
     */
    minWidth?: `${number}px`;

    /**
     * The minimum height in pixels, such as `"240px"`.
     * Default: 10% of the split.
     */
    minHeight?: `${number}px`;

    /**
     * Set to `false` to remove the maximize button. Default: `true`.
     */
    maximizable?: boolean;
  };
  Blocks: WindowFrameBlocks;
}

/**
 * The `TileTree` renders each tile in a slot that it moves between its tiles.
 * The marker finds that slot during the render, so the tree can read the `@size`
 * before it splits a tile for this one.
 */
const marker = () => document.createTextNode("");

type Place = NonNullable<ReturnType<typeof placeOf>>;

const isMaximized = (place: Place) => place.host.isMaximized(place.item);

/**
 * Glint does not narrow `place` with `and` in a template.
 */
const toggler = (place: Place | undefined, maximizable: boolean | undefined) =>
  place && maximizable !== false ? () => place.host.toggleMaximized(place.item) : undefined;

/**
 * A panel in a `TileTree`, with a title bar, a body, and an optional footer.
 *
 * Outside a `TileTree`, it renders in place.
 */
export const Tile: TOC<TileSignature> = <template>
  {{#let (marker) as |here|}}
    {{here}}
    {{#let (slotOf here) as |slot|}}
      {{askSize slot @size @minWidth @minHeight}}
      {{#let (placeOf slot) (uniqueId) as |place titleId|}}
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
            @maximized={{if place (isMaximized place)}}
            @onMaximize={{toggler place @maximizable}}
            @moveWith={{dragTile}}
            @hasFooter={{has-block "footer"}}
          >
            <:default>{{yield}}</:default>
            <:footer>{{yield to="footer"}}</:footer>
          </Frame>
        </section>
      {{/let}}
    {{/let}}
  {{/let}}
</template>;
