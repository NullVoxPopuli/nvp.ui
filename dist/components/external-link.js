import "./external-link.css"
import '../variables-goOgJf2v.js';
import OpenInNewSvg from '@material-symbols/svg-600/outlined/open_in_new.svg';
import { ExternalLink as ExternalLink$1 } from 'ember-primitives/components/external-link';
import { Icon } from './-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const ExternalLink = setComponentTemplate(precompileTemplate("<PrimitiveExternalLink class=\"nvp__external-link\" ...attributes>\n  <span class=\"nvp__external-link__link-content\">{{yield}}</span>\n  <Icon @svg={{OpenInNewSvg}} />\n</PrimitiveExternalLink>", {
  strictMode: true,
  scope: () => ({
    PrimitiveExternalLink: ExternalLink$1,
    Icon,
    OpenInNewSvg
  })
}), templateOnly());

export { ExternalLink };
//# sourceMappingURL=external-link.js.map
