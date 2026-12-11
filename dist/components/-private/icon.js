import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

/**
 * svg-jar removes the size of the file, and Material Symbols files have no fill.
 * So an icon is as big as the text and has the text color.
 * Attributes given by the caller win.
 */
const Icon = setComponentTemplate(precompileTemplate("<@svg width=\"1em\" height=\"1em\" fill=\"currentColor\" aria-hidden=\"true\" ...attributes />", {
  strictMode: true
}), templateOnly());

export { Icon };
//# sourceMappingURL=icon.js.map
