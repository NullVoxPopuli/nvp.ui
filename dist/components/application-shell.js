import "./application-shell.css"
import 'ember-mobile-menu/themes/android';
import '../variables-C-wD4isD.js';
import { htmlSafe } from '@ember/template';
import MenuWrapper from 'ember-mobile-menu/components/mobile-menu-wrapper';
export { applicationShellScrollElement } from './application-shell-scroll.js';
import { Header } from './header.js';
import { Shell } from './shell.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

function menuProgress(position) {
  return htmlSafe(`--menu-progress: ${position ?? 0}`);
}
/**
 * ember-mobile-menu starts with a 15px edge zone.
 *
 * In iOS Safari, ember-mobile-menu ignores the outer 15px,
 * so that the browser back swipe still works.
 * With a 15px zone, that leaves nothing to swipe from.
 *
 * 24px is the padding of the content pane.
 * The zone covers that gutter and no content.
 *
 * A wider zone reaches into the content.
 * Then the menu takes swipes that start on a code block or a range slider.
 * The code block does not scroll, and the slider does not move.
 */
const SWIPE_EDGE_WIDTH = 24;
const ApplicationShell = setComponentTemplate(precompileTemplate("<Shell>\n  <MenuWrapper @embed={{true}} @openDetectionWidth={{SWIPE_EDGE_WIDTH}} as |mmw|>\n    <mmw.MobileMenu @mode=\"push\" @maxWidth={{200}} as |mm|>\n      {{!-- template-lint-disable no-invalid-interactive --}}\n      <div role=\"presentation\" {{on \"click\" mm.actions.close}}>\n        {{yield to=\"nav\"}}\n      </div>\n    </mmw.MobileMenu>\n\n    <mmw.Content>\n      <Header>\n        <:left>\n          <mmw.Toggle>\n            <span class=\"nvp__hamburger\" style={{menuProgress mmw.relativePosition}}>\n              <span class=\"nvp__hamburger__bar\"></span>\n              <span class=\"nvp__hamburger__bar\"></span>\n              <span class=\"nvp__hamburger__bar\"></span>\n            </span>\n          </mmw.Toggle>\n          {{yield to=\"headerLeft\"}}\n        </:left>\n        <:right>\n          {{yield to=\"headerRight\"}}\n        </:right>\n      </Header>\n\n      <div class=\"nvp__application-shell__layout\">\n        <div class=\"nvp__application-shell__sidebar\">\n          {{yield to=\"nav\"}}\n        </div>\n        <main class=\"nvp__application-shell__content\">\n          {{yield}}\n        </main>\n      </div>\n    </mmw.Content>\n  </MenuWrapper>\n</Shell>", {
  strictMode: true,
  scope: () => ({
    Shell,
    MenuWrapper,
    SWIPE_EDGE_WIDTH,
    Header,
    menuProgress
  })
}), templateOnly());

export { ApplicationShell };
//# sourceMappingURL=application-shell.js.map
