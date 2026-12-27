import CloseSvg from '@material-symbols/svg-600/outlined/close.svg';
import { Button } from '../button.js';
import { Icon } from './icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

const DismissButton = setComponentTemplate(precompileTemplate("<Button @variant=\"bare\" @onClick={{@onClick}} aria-label={{@label}} ...attributes>\n  <Icon @svg={{CloseSvg}} class=\"nvp__dismiss-icon\" />\n</Button>", {
  strictMode: true,
  scope: () => ({
    Button,
    Icon,
    CloseSvg
  })
}), templateOnly());

export { DismissButton };
//# sourceMappingURL=dismiss-button.js.map
