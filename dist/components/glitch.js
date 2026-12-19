import "./glitch.css"
import '../variables-goOgJf2v.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * A colored copy of the content behind the real content.
 * `inert` keeps links and buttons in the copy out of the tab order.
 */
const Copy = setComponentTemplate(precompileTemplate("<span class=\"nvp__glitch__copy\" data-at={{@at}} aria-hidden=\"true\" inert>{{yield}}</span>", {
  strictMode: true
}), templateOnly());
/**
 * Content that tears into skewed, colored slices, like a broken video signal.
 * On hover or focus, it glitches without a pause.
 *
 * The copies are `aria-hidden`, `inert`, and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the copies hold still.
 */
const Glitch = setComponentTemplate(precompileTemplate("<span class=\"nvp__glitch\" ...attributes>\n  <Copy @at=\"before\">{{yield}}</Copy>\n  <Copy @at=\"after\">{{yield}}</Copy>\n  <span class=\"nvp__glitch__content\">{{yield}}</span>\n</span>", {
  strictMode: true,
  scope: () => ({
    Copy
  })
}), templateOnly());

export { Glitch };
//# sourceMappingURL=glitch.js.map
