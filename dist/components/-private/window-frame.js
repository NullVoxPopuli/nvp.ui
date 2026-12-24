import "./window-frame.css"
import '../../variables-C-wD4isD.js';
import '../../focus-B2C8uXTW.js';
import CloseFullscreenSvg from '@material-symbols/svg-600/outlined/close_fullscreen.svg';
import OpenInFullSvg from '@material-symbols/svg-600/outlined/open_in_full.svg';
import { Button } from '../button.js';
import { DismissButton } from './dismiss-button.js';
import { Icon } from './icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * The title bar, the body and the footer, inside a `<dialog>` or a `<section>`.
 * `@moveWith` is what a drag on the title bar does: move a floating window, or move a tile.
 */
const Frame = setComponentTemplate(precompileTemplate("{{#if (eq @decorations false)}}\n  <div class=\"nvp__window__drag-strip\" aria-hidden=\"true\" {{@moveWith}}></div>\n{{else}}\n  <div class=\"nvp__window__title-bar\" {{@moveWith}}>\n    <h2 id={{@titleId}} class=\"nvp__window__title\">{{@title}}</h2>\n\n    {{#if @onMaximize}}\n      {{!-- One button for both, so the focus stays on it. --}}\n      <Button @variant=\"bare\" @onClick={{@onMaximize}} class=\"nvp__window__maximize\" aria-label={{if @maximized \"Restore\" \"Maximize\"}}>\n        {{#if @maximized}}\n          <Icon @svg={{CloseFullscreenSvg}} />\n        {{else}}\n          <Icon @svg={{OpenInFullSvg}} />\n        {{/if}}\n      </Button>\n    {{/if}}\n\n    {{#if @onClose}}\n      <DismissButton class=\"nvp__window__close\" @label={{if @closeLabel @closeLabel \"Close\"}} @onClick={{@onClose}} />\n    {{/if}}\n  </div>\n{{/if}}\n\n<div class=\"nvp__window__body\">\n  {{yield}}\n</div>\n\n{{#if @hasFooter}}\n  <div class=\"nvp__window__footer\">\n    {{yield to=\"footer\"}}\n  </div>\n{{/if}}", {
  strictMode: true,
  scope: () => ({
    Button,
    Icon,
    CloseFullscreenSvg,
    OpenInFullSvg,
    DismissButton
  })
}), templateOnly());

export { Frame };
//# sourceMappingURL=window-frame.js.map
