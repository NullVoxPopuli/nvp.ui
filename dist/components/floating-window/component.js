import { uniqueId } from '@ember/helper';
import { dragDialog } from '../-private/drag-dialog.js';
import { Frame } from '../-private/window-frame.js';
import { windowStack } from '../-private/window-stack.js';
import { resizeDialog } from './resize.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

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
const EDGES = ["top", "right", "bottom", "left", "top left", "top right", "bottom right", "bottom left"];
/**
 * A window that does not block the page.
 * Many windows can be open at the same time.
 *
 * The window is open while it renders, so wrap it in an `{{#if}}` or an `{{#each}}`.
 * It renders at the end of `<body>`, above the page, also when it renders inside a `Tile`.
 * A pointer drag on the title bar moves it, inside the viewport.
 * A pointer drag on an edge or a corner resizes it.
 * The window that last got the focus, or a click, is in front.
 *
 * To place windows side by side in the page instead, use a `TileTree` of `Tile`s.
 */
const FloatingWindow = setComponentTemplate(precompileTemplate("{{#in-element (pageBody) insertBefore=null}}\n  {{#let (uniqueId) as |titleId|}}\n    <dialog class=\"nvp__window\" aria-labelledby={{unless (eq @decorations false) titleId}} aria-label={{if (eq @decorations false) @title}} {{windowStack @onClose}} ...attributes>\n      <Frame @title={{@title}} @titleId={{titleId}} @decorations={{@decorations}} @onClose={{@onClose}} @closeLabel={{@closeLabel}} @moveWith={{dragDialog}} @hasFooter={{has-block \"footer\"}}>\n        <:default>{{yield}}</:default>\n        <:footer>{{yield to=\"footer\"}}</:footer>\n      </Frame>\n\n      {{#each EDGES as |edge|}}\n        <div class=\"nvp__window__resize\" data-edge={{edge}} {{resizeDialog edge}}></div>\n      {{/each}}\n    </dialog>\n  {{/let}}\n{{/in-element}}", {
  strictMode: true,
  scope: () => ({
    pageBody,
    uniqueId,
    windowStack,
    Frame,
    dragDialog,
    EDGES,
    resizeDialog
  })
}), templateOnly());

export { FloatingWindow };
//# sourceMappingURL=component.js.map
