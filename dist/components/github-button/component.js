import "./styles.css"
import '../../variables-C-wD4isD.js';
import '../../focus-B2C8uXTW.js';
import '../../button-Dmgaj7nH.js';
import '../../sr-only-CZPEVj3H.js';
import { ExternalLink } from 'ember-primitives/components/external-link';
import { GitHubLogo } from '../github-logo.js';
import { githubUrl } from './url.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * A link to a GitHub repository, with the look of a Button.
 */
const GitHubButton = setComponentTemplate(precompileTemplate("<ExternalLink class=\"nvp__button nvp__github-button\" href={{githubUrl @repo}} ...attributes>\n  <GitHubLogo />\n  <span class=\"nvp__github-button__text\">\n    {{~#if (has-block)}}{{yield}}{{else}}GitHub{{/if~}}\n  </span>\n</ExternalLink>", {
  strictMode: true,
  scope: () => ({
    ExternalLink,
    githubUrl,
    GitHubLogo
  })
}), templateOnly());

export { GitHubButton };
//# sourceMappingURL=component.js.map
