import "./callout.css"
import '../variables-C-wD4isD.js';
import ImportantSvg from '@material-symbols/svg-600/outlined/feedback-fill.svg';
import TipSvg from '@material-symbols/svg-600/outlined/lightbulb-fill.svg';
import DangerSvg from '@material-symbols/svg-600/outlined/report-fill.svg';
import WarningSvg from '@material-symbols/svg-600/outlined/warning-fill.svg';
import { Icon } from './-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const VARIANTS = {
  tip: {
    title: "Tip",
    icon: TipSvg
  },
  important: {
    title: "Important",
    icon: ImportantSvg
  },
  warning: {
    title: "Warning",
    icon: WarningSvg
  },
  danger: {
    title: "Danger",
    icon: DangerSvg
  }
};
const variantOf = variant => VARIANTS[variant];
/**
 * A box that makes a part of the page stand out from the text around it.
 *
 * It is part of the content, so screen readers read it in its place on the page.
 * For a message about something that just happened, use a `<StatusBar>` or a `<Toast>`.
 */
const Callout = setComponentTemplate(precompileTemplate("<div class=\"nvp__callout\" role=\"note\" data-variant={{@variant}} ...attributes>\n  {{#let (variantOf @variant) as |variant|}}\n    <div class=\"nvp__callout__title\">\n      <Icon @svg={{variant.icon}} class=\"nvp__callout__icon\" />\n      <span>{{if @title @title variant.title}}</span>\n    </div>\n  {{/let}}\n\n  <div class=\"nvp__callout__content\">{{yield}}</div>\n</div>", {
  strictMode: true,
  scope: () => ({
    variantOf,
    Icon
  })
}), templateOnly());

export { Callout };
//# sourceMappingURL=callout.js.map
