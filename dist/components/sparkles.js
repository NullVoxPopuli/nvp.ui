import "./sparkles.css"
import '../variables-goOgJf2v.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * The 4-point star from the replay-repeat welcome art.
 */
const Star = setComponentTemplate(precompileTemplate("<svg class=\"nvp__sparkles__star\" data-at={{@at}} viewBox=\"0 0 20 20\" aria-hidden=\"true\" focusable=\"false\">\n  <path d=\"M10 0Q10 10 20 10Q10 10 10 20Q10 10 0 10Q10 10 10 0Z\" />\n</svg>", {
  strictMode: true
}), templateOnly());
/**
 * Decorative stars that twinkle around some content.
 *
 * The stars are `aria-hidden` and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the stars hold still.
 */
const Sparkles = setComponentTemplate(precompileTemplate("<span class=\"nvp__sparkles\" ...attributes>\n  {{yield}}\n  <Star @at=\"start\" />\n  <Star @at=\"top\" />\n  <Star @at=\"end\" />\n</span>", {
  strictMode: true,
  scope: () => ({
    Star
  })
}), templateOnly());

export { Sparkles };
//# sourceMappingURL=sparkles.js.map
