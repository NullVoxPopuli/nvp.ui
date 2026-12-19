import _asset_0_ from "./-private/icons/github.svg"
import '../logo-CpGE_UPm.js';
import '../sr-only-g5BBISFg.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

var GitHubSvg = _asset_0_;

/**
 * The GitHub mark, from Octicons. It is as tall as the text and has the text color.
 */
const GitHubLogo = setComponentTemplate(precompileTemplate("<GitHubSvg class=\"nvp__logo nvp__github-logo\" fill=\"currentColor\" aria-hidden=\"true\" ...attributes />", {
  strictMode: true,
  scope: () => ({
    GitHubSvg
  })
}), templateOnly());

export { GitHubLogo };
//# sourceMappingURL=github-logo.js.map
