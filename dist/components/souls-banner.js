import "./souls-banner.css"
import '../variables-C-wD4isD.js';
import { modifier } from 'ember-modifier';
import { Banner } from './banner.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const messageColor = modifier((element, [color]) => {
  if (color) {
    element.style.setProperty("--souls-banner-color", color);
  } else {
    element.style.removeProperty("--souls-banner-color");
  }
});
/**
 * A large message in a dark band, like the death screen of a soulslike game.
 *
 * The echo is `aria-hidden` and `inert`, so screen readers read the message once.
 */
const SoulsBanner = setComponentTemplate(precompileTemplate("<Banner @isShowing={{@isShowing}} class=\"nvp__souls-banner\" {{messageColor @color}} ...attributes>\n  <span class=\"nvp__souls-banner__text\">\n    <span class=\"nvp__souls-banner__message\">{{yield}}</span>\n    {{#if @echo}}\n      <span class=\"nvp__souls-banner__echo\" aria-hidden=\"true\" inert>{{yield}}</span>\n    {{/if}}\n  </span>\n</Banner>", {
  strictMode: true,
  scope: () => ({
    Banner,
    messageColor
  })
}), templateOnly());

export { SoulsBanner };
//# sourceMappingURL=souls-banner.js.map
