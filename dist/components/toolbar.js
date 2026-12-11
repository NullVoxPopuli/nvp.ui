import "./toolbar.css"
import '../variables-goOgJf2v.js';
import '../focus-C7z7jBjO.js';
import '../button-group-o3sOTGbQ.js';
import { getTabsterAttribute, MoverDirections } from 'tabster';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * Tabster (set up by `setupTabster` from ember-primitives) moves the focus:
 * the toolbar is one tab stop, and Tab goes back to the control that had the focus last.
 *
 * Tabster does not wrap from the last control to the first,
 * because APG gives no wrap as the default.
 */
const HORIZONTAL = getTabsterAttribute({
  mover: {
    direction: MoverDirections.Horizontal,
    memorizeCurrent: true
  }
}, true);
const VERTICAL = getTabsterAttribute({
  mover: {
    direction: MoverDirections.Vertical,
    memorizeCurrent: true
  }
}, true);
const isVertical = orientation => orientation === "vertical";
const Toolbar = setComponentTemplate(precompileTemplate("<div class=\"nvp__toolbar\" role=\"toolbar\" aria-orientation={{if (isVertical @orientation) \"vertical\" \"horizontal\"}} data-tabster={{if (isVertical @orientation) VERTICAL HORIZONTAL}} ...attributes>\n  {{yield}}\n</div>", {
  strictMode: true,
  scope: () => ({
    isVertical,
    VERTICAL,
    HORIZONTAL
  })
}), templateOnly());

export { Toolbar };
//# sourceMappingURL=toolbar.js.map
