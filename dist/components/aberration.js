import "./aberration.css"
import '../variables-goOgJf2v.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * A colored copy of the content behind the real content.
 * `inert` keeps links and buttons in the copy out of the tab order.
 */
const Copy = setComponentTemplate(precompileTemplate("<span class=\"nvp__aberration__copy\" data-at={{@at}} aria-hidden=\"true\" inert>{{yield}}</span>", {
  strictMode: true
}), templateOnly());
/**
 * Content with colored fringes, like the color edges of a cheap camera lens.
 *
 * The copies are `aria-hidden`, `inert`, and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the copies hold still.
 */
const Aberration = setComponentTemplate(precompileTemplate("<span class=\"nvp__aberration\" ...attributes>\n  <Copy @at=\"before\">{{yield}}</Copy>\n  <Copy @at=\"after\">{{yield}}</Copy>\n  <span class=\"nvp__aberration__content\">{{yield}}</span>\n</span>", {
  strictMode: true,
  scope: () => ({
    Copy
  })
}), templateOnly());

export { Aberration };
//# sourceMappingURL=aberration.js.map
