import "./styles.css"
import '../../variables-goOgJf2v.js';
import '../../focus-C7z7jBjO.js';
import '../../button-BPgeLyPB.js';
import '../../sr-only-g5BBISFg.js';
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
