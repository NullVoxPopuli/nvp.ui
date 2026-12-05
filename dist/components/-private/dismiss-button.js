import { Button } from '../button.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

const DismissButton = setComponentTemplate(precompileTemplate("<Button @variant=\"bare\" @onClick={{@onClick}} aria-label={{@label}} ...attributes>\n  <svg class=\"nvp__dismiss-icon\" viewBox=\"0 0 16 16\" width=\"1em\" height=\"1em\" aria-hidden=\"true\"><path d=\"M4 4l8 8M12 4l-8 8\" stroke=\"currentColor\" stroke-width=\"1.75\" stroke-linecap=\"round\" fill=\"none\" /></svg>\n</Button>", {
  strictMode: true,
  scope: () => ({
    Button
  })
}), templateOnly());

export { DismissButton };
//# sourceMappingURL=dismiss-button.js.map
