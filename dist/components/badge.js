import "./badge.css"
import '../variables-goOgJf2v.js';
import { Button } from './button.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const Badge = setComponentTemplate(precompileTemplate("<span class=\"nvp__badge\" data-variant={{@variant}} ...attributes>\n  {{#if (or (has-block \"start\") @start)}}\n    <span class=\"nvp__badge__start\">{{@start}}{{yield to=\"start\"}}</span>\n  {{/if}}\n\n  <span class=\"nvp__badge__text\">{{yield}}</span>\n\n  {{#if (or (has-block \"end\") @end)}}\n    <span class=\"nvp__badge__end\">{{@end}}{{yield to=\"end\"}}</span>\n  {{/if}}\n\n  {{#if (has-block \"button\")}}\n    <span class=\"nvp__badge__button\">\n      {{yield (component Button variant=\"bare\") to=\"button\"}}\n    </span>\n  {{/if}}\n</span>", {
  strictMode: true,
  scope: () => ({
    Button
  })
}), templateOnly());

export { Badge };
//# sourceMappingURL=badge.js.map
