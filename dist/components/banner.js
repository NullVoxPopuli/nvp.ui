import "./banner.css"
import '../variables-goOgJf2v.js';
import { modifier } from 'ember-modifier';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * The banner joins the top layer once, when it renders,
 * so it shows above the rest of the page.
 * Only a dialog or popover that opens after it goes in front of it.
 */
const showPopover = modifier(element => {
  element.showPopover();
});
/**
 * The banner stays in the page while it is hidden,
 * so that screen readers know the live region before the message shows.
 */
const Banner = setComponentTemplate(precompileTemplate("<div class=\"nvp__banner\" popover=\"manual\" role=\"status\" data-showing={{@isShowing}} data-variant={{if @variant @variant \"info\"}} {{showPopover}} ...attributes>\n  {{yield}}\n</div>", {
  strictMode: true,
  scope: () => ({
    showPopover
  })
}), templateOnly());

export { Banner };
//# sourceMappingURL=banner.js.map
