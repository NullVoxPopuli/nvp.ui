import "./window-frame.css"
import '../../variables-goOgJf2v.js';
import '../../focus-C7z7jBjO.js';
import { DismissButton } from './dismiss-button.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * The title bar, the body and the footer, inside a `<dialog>` or a `<section>`.
 * `@moveWith` is what a drag on the title bar does: move a floating window, or move a tile.
 */
const Frame = setComponentTemplate(precompileTemplate("{{#if (eq @decorations false)}}\n  <div class=\"nvp__window__drag-strip\" aria-hidden=\"true\" {{@moveWith}}></div>\n{{else}}\n  <div class=\"nvp__window__title-bar\" {{@moveWith}}>\n    <h2 id={{@titleId}} class=\"nvp__window__title\">{{@title}}</h2>\n\n    {{#if @onClose}}\n      <DismissButton class=\"nvp__window__close\" @label={{if @closeLabel @closeLabel \"Close\"}} @onClick={{@onClose}} />\n    {{/if}}\n  </div>\n{{/if}}\n\n<div class=\"nvp__window__body\">\n  {{yield}}\n</div>\n\n{{#if @hasFooter}}\n  <div class=\"nvp__window__footer\">\n    {{yield to=\"footer\"}}\n  </div>\n{{/if}}", {
  strictMode: true,
  scope: () => ({
    DismissButton
  })
}), templateOnly());

export { Frame };
//# sourceMappingURL=window-frame.js.map
