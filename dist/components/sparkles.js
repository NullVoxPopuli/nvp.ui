import _asset_0_ from "./-private/icons/sparkle.svg"
import "./sparkles.css"
import '../variables-goOgJf2v.js';
import { Icon } from './-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

var Sparkle = _asset_0_;

/**
 * Decorative stars that twinkle around some content.
 *
 * The stars are `aria-hidden` and absolutely positioned,
 * so screen readers and the layout only see the content.
 *
 * Under `prefers-reduced-motion: reduce`, the stars hold still.
 */
const Sparkles = setComponentTemplate(precompileTemplate("<span class=\"nvp__sparkles\" ...attributes>\n  {{yield}}\n  <Icon @svg={{Sparkle}} class=\"nvp__sparkles__star\" data-at=\"start\" />\n  <Icon @svg={{Sparkle}} class=\"nvp__sparkles__star\" data-at=\"top\" />\n  <Icon @svg={{Sparkle}} class=\"nvp__sparkles__star\" data-at=\"end\" />\n</span>", {
  strictMode: true,
  scope: () => ({
    Icon,
    Sparkle
  })
}), templateOnly());

export { Sparkles };
//# sourceMappingURL=sparkles.js.map
