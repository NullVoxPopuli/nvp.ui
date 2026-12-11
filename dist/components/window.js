import "./window.css"
import '../variables-goOgJf2v.js';
import '../focus-C7z7jBjO.js';
import { uniqueId } from '@ember/helper';
import { DismissButton } from './-private/dismiss-button.js';
import { dragDialog } from './-private/drag-dialog.js';
import { dragTile } from './-private/drag-tile.js';
import { resizeDialog } from './-private/resize-dialog.js';
import { windowStack } from './-private/window-stack.js';
import { askSize, slotOf } from './-private/window-tiles.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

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
const EDGES = ["top", "right", "bottom", "left", "top left", "top right", "bottom right", "bottom left"];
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
 * A drag on the title bar moves it to another tile.
 */
const Window = setComponentTemplate(precompileTemplate("{{#let (marker) as |here|}}\n  {{here}}\n  {{#let (slotOf here) as |slot|}}\n    {{askSize slot @size}}\n    {{#in-element (if slot slot (pageBody)) insertBefore=null}}\n      {{#let (uniqueId) as |titleId|}}\n        <dialog class=\"nvp__window\" aria-labelledby={{unless (eq @decorations false) titleId}} aria-label={{if (eq @decorations false) @title}} data-tiled={{if slot true}} {{windowStack @onClose}} ...attributes>\n          {{#unless (eq @decorations false)}}\n            <div class=\"nvp__window__title-bar\" {{dragDialog}} {{dragTile}}>\n              <h2 id={{titleId}} class=\"nvp__window__title\">{{@title}}</h2>\n\n              {{#if @onClose}}\n                <DismissButton class=\"nvp__window__close\" @label={{if @closeLabel @closeLabel \"Close\"}} @onClick={{@onClose}} />\n              {{/if}}\n            </div>\n          {{/unless}}\n\n          <div class=\"nvp__window__body\">\n            {{yield}}\n          </div>\n\n          {{#if (has-block \"footer\")}}\n            <div class=\"nvp__window__footer\">\n              {{yield to=\"footer\"}}\n            </div>\n          {{/if}}\n\n          {{#unless slot}}\n            {{#each EDGES as |edge|}}\n              <div class=\"nvp__window__resize\" data-edge={{edge}} {{resizeDialog edge}}></div>\n            {{/each}}\n          {{/unless}}\n        </dialog>\n      {{/let}}\n    {{/in-element}}\n  {{/let}}\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    marker,
    slotOf,
    askSize,
    pageBody,
    uniqueId,
    windowStack,
    dragDialog,
    dragTile,
    DismissButton,
    EDGES,
    resizeDialog
  })
}), templateOnly());

export { Window };
//# sourceMappingURL=window.js.map
