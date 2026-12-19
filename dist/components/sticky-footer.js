import "./sticky-footer.css"
import '../variables-goOgJf2v.js';
import { StickyFooter as StickyFooter$1 } from 'ember-primitives/layout/sticky-footer';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * A footer at the bottom of the window when the content is short,
 * and after the content when the content is long.
 *
 * The page scrolls, not an element inside it,
 * so that a phone can hide its browser bars on scroll.
 */
const StickyFooter = setComponentTemplate(precompileTemplate("<PrimitiveStickyFooter class=\"nvp__sticky-footer\" ...attributes>\n  <:content>{{yield to=\"content\"}}</:content>\n  <:footer>\n    <footer class=\"nvp__sticky-footer__bar\">\n      <div class=\"nvp__sticky-footer__inner\">\n        <div class=\"nvp__sticky-footer__left\">{{yield to=\"left\"}}</div>\n        <div class=\"nvp__sticky-footer__right\">{{yield to=\"right\"}}</div>\n      </div>\n    </footer>\n  </:footer>\n</PrimitiveStickyFooter>", {
  strictMode: true,
  scope: () => ({
    PrimitiveStickyFooter: StickyFooter$1
  })
}), templateOnly());

export { StickyFooter };
//# sourceMappingURL=sticky-footer.js.map
