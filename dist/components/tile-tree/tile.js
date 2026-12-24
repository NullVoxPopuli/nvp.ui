import { uniqueId } from '@ember/helper';
import { Frame } from '../-private/window-frame.js';
import { windowStack } from '../-private/window-stack.js';
import { placeOf, askSize, slotOf } from '../-private/window-tiles.js';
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
const isMaximized = place => place.host.isMaximized(place.item);
/**
 * Glint does not narrow `place` with `and` in a template.
 */
const toggler = (place, maximizable) => place && maximizable !== false ? () => place.host.toggleMaximized(place.item) : undefined;
/**
 * A window that fills a tile of a `TileTree`.
 * It is a `<section>`, a region of the page, so it does not take the focus when it renders.
 *
 * A drag on the title bar moves it to another tile.
 * The maximize button in the title bar makes it cover the whole `TileTree`,
 * and the restore button puts it back in its tile.
 * Without decorations, a drag on the strip at the top does the same.
 * Outside a `TileTree`, it renders in place.
 */
const Tile = setComponentTemplate(precompileTemplate("{{#let (marker) as |here|}}\n  {{here}}\n  {{#let (slotOf here) as |slot|}}\n    {{askSize slot @size @minWidth @minHeight}}\n    {{#let (placeOf slot) (uniqueId) as |place titleId|}}\n      <section class=\"nvp__window\" aria-labelledby={{unless (eq @decorations false) titleId}} aria-label={{if (eq @decorations false) @title}} data-tiled {{windowStack @onClose}} ...attributes>\n        <Frame @title={{@title}} @titleId={{titleId}} @decorations={{@decorations}} @onClose={{@onClose}} @closeLabel={{@closeLabel}} @maximized={{if place (isMaximized place)}} @onMaximize={{toggler place @maximizable}} @moveWith={{dragTile}} @hasFooter={{has-block \"footer\"}}>\n          <:default>{{yield}}</:default>\n          <:footer>{{yield to=\"footer\"}}</:footer>\n        </Frame>\n      </section>\n    {{/let}}\n  {{/let}}\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    marker,
    slotOf,
    askSize,
    placeOf,
    uniqueId,
    windowStack,
    Frame,
    isMaximized,
    toggler,
    dragTile
  })
}), templateOnly());

export { Tile };
//# sourceMappingURL=tile.js.map
