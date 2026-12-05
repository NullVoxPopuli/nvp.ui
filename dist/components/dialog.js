import "./dialog.css"
import '../variables-goOgJf2v.js';
import '../focus-C7z7jBjO.js';
import { uniqueId } from '@ember/helper';
import { Modal } from 'ember-primitives/components/dialog';
import { dragDialog } from './-private/drag-dialog.js';
import { Button } from './button.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const CloseIcon = setComponentTemplate(precompileTemplate("<svg viewBox=\"0 0 16 16\" width=\"16\" height=\"16\" aria-hidden=\"true\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" ...attributes>\n  <path d=\"M4 4l8 8M12 4l-8 8\" />\n</svg>", {
  strictMode: true
}), templateOnly());
const DialogContent = setComponentTemplate(precompileTemplate("{{#let (uniqueId) as |titleId|}}\n  <@Dialog class=\"nvp__dialog\" aria-labelledby={{titleId}} ...attributes>\n    <div class=\"nvp__dialog__title-bar\" {{dragDialog}}>\n      <h2 id={{titleId}} class=\"nvp__dialog__title\">{{@title}}</h2>\n\n      <Button @variant=\"bare\" @onClick={{@close}} class=\"nvp__dialog__close\" aria-label={{if @closeLabel @closeLabel \"Close\"}}>\n        <CloseIcon />\n      </Button>\n    </div>\n\n    <div class=\"nvp__dialog__body\">\n      {{yield (hash close=@close)}}\n    </div>\n\n    {{#if (has-block \"footer\")}}\n      <div class=\"nvp__dialog__footer\">\n        {{yield (hash close=@close) to=\"footer\"}}\n      </div>\n    {{/if}}\n  </@Dialog>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    uniqueId,
    dragDialog,
    Button,
    CloseIcon
  })
}), templateOnly());
/**
 * A modal `<dialog>` with a title bar, a body and an optional footer.
 * A pointer drag on the title bar moves it, inside the viewport.
 *
 * It is a styled `Modal` from ember-primitives,
 * so the block gives the same `isOpen`, `open`, `close` and `focusOnClose`.
 */
const Dialog = setComponentTemplate(precompileTemplate("<Modal @open={{@open}} @onClose={{@onClose}} as |m|>\n  {{yield (hash isOpen=m.isOpen open=m.open close=m.close focusOnClose=m.focusOnClose Dialog=(component DialogContent Dialog=m.Dialog close=m.close))}}\n</Modal>", {
  strictMode: true,
  scope: () => ({
    Modal,
    DialogContent
  })
}), templateOnly());

export { Dialog };
//# sourceMappingURL=dialog.js.map
