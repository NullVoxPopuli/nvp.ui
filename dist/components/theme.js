import '../variables-C-wD4isD.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

const Theme = setComponentTemplate(precompileTemplate("<div class=\"theme-{{@name}}\">\n  {{yield}}\n</div>", {
  strictMode: true
}), templateOnly());

export { Theme };
//# sourceMappingURL=theme.js.map
