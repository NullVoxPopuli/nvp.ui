import "./avatar.css"
import '../variables-C-wD4isD.js';
import PersonSvg from '@material-symbols/svg-600/outlined/person-fill.svg';
import { Avatar as Avatar$1 } from 'ember-primitives/components/avatar';
import { Icon } from './-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const orNum = (a, b) => a ?? b;
const Avatar = setComponentTemplate(precompileTemplate("<PrimitiveAvatar class=\"nvp__avatar\" data-size={{or @size \"medium\"}} @src={{@src}} ...attributes as |avatar|>\n  <avatar.Image alt={{@alt}} />\n  <avatar.Fallback @delayMs={{orNum @delayMs 200}}>\n    {{#if (has-block \"fallback\")}}\n      {{yield to=\"fallback\"}}\n    {{else}}\n      <Icon @svg={{PersonSvg}} width=\"60%\" height=\"60%\" />\n    {{/if}}\n  </avatar.Fallback>\n</PrimitiveAvatar>", {
  strictMode: true,
  scope: () => ({
    PrimitiveAvatar: Avatar$1,
    orNum,
    Icon,
    PersonSvg
  })
}), templateOnly());
const AvatarGroup = setComponentTemplate(precompileTemplate("<div class=\"nvp__avatar-group\" data-size={{or @size \"medium\"}} role=\"group\" ...attributes>\n  {{yield}}\n</div>", {
  strictMode: true
}), templateOnly());

export { Avatar, AvatarGroup };
//# sourceMappingURL=avatar.js.map
