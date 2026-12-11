import _asset_0_ from "./-private/icons/ember.svg"
import '../logo-CpGE_UPm.js';
import '../sr-only-g5BBISFg.js';
import { emberLogoFill } from './-private/ember-logo-color.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

var EmberSvg = _asset_0_;

/**
 * The Ember wordmark. It is as tall as the text.
 * The fill is set after the caller attributes, so the logo always has a color from the Ember brand guidelines.
 */
const EmberLogo = setComponentTemplate(precompileTemplate("<EmberSvg class=\"nvp__logo nvp__ember-logo\" aria-hidden=\"true\" ...attributes fill={{emberLogoFill @color}} />", {
  strictMode: true,
  scope: () => ({
    EmberSvg,
    emberLogoFill
  })
}), templateOnly());

export { EmberLogo };
//# sourceMappingURL=ember-logo.js.map
