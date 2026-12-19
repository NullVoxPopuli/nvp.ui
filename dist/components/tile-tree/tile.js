import { uniqueId } from '@ember/helper';
import { Frame } from '../-private/window-frame.js';
import { windowStack } from '../-private/window-stack.js';
import { slotOf, askSize } from '../-private/window-tiles.js';
import { dragTile } from './drag-tile.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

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
const Tile = setComponentTemplate(precompileTemplate("{{#let (marker) as |here|}}\n  {{here}}\n  {{askSize (slotOf here) @size}}\n{{/let}}\n{{#let (uniqueId) as |titleId|}}\n  <section class=\"nvp__window\" aria-labelledby={{unless (eq @decorations false) titleId}} aria-label={{if (eq @decorations false) @title}} data-tiled {{windowStack @onClose}} ...attributes>\n    <Frame @title={{@title}} @titleId={{titleId}} @decorations={{@decorations}} @onClose={{@onClose}} @closeLabel={{@closeLabel}} @moveWith={{dragTile}} @hasFooter={{has-block \"footer\"}}>\n      <:default>{{yield}}</:default>\n      <:footer>{{yield to=\"footer\"}}</:footer>\n    </Frame>\n  </section>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    marker,
    askSize,
    slotOf,
    uniqueId,
    windowStack,
    Frame,
    dragTile
  })
}), templateOnly());

export { Tile };
//# sourceMappingURL=tile.js.map
