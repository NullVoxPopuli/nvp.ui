import "./styles.css"
import '../../variables-C-wD4isD.js';
import '../../focus-B2C8uXTW.js';
import '../../sr-only-CZPEVj3H.js';
import '../../button-group-B-D_LHXL.js';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import { on } from '@ember/modifier';
import HelpSvg from '@material-symbols/svg-600/outlined/help.svg';
import { modifier } from 'ember-modifier';
import { getTabsterAttribute, MoverDirections } from 'tabster';
import { Icon } from '../-private/icon.js';
import { measure, play } from './flip.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';
import { g, i } from 'decorator-transforms/runtime';

;

/**
 * The text of a control that shows only an icon.
 *
 * Screen readers read it as the name of the control.
 * On the screen, it shows only while the toolbar shows its labels.
 *
 * The toolbar yields it as `Label`. A component that renders a control
 * in a toolbar can import it instead.
 */
const ToolbarLabel = setComponentTemplate(precompileTemplate("<span class=\"nvp__toolbar__label\" ...attributes>{{yield}}</span>", {
  strictMode: true
}), templateOnly());
/**
 * The toolbar yields it as `LabelsToggle`.
 */
const LabelsToggle = setComponentTemplate(precompileTemplate("<button type=\"button\" class=\"nvp__toolbar__labels-toggle\" data-show-on={{if @showOn @showOn \"touch\"}} aria-pressed={{if @pressed \"true\" \"false\"}} title=\"Show labels\" {{on \"click\" @onClick}} ...attributes>\n  {{#if (has-block)}}\n    {{yield}}\n  {{else}}\n    <Icon @svg={{HelpSvg}} />\n  {{/if}}\n  <ToolbarLabel>Show labels</ToolbarLabel>\n</button>", {
  strictMode: true,
  scope: () => ({
    on,
    Icon,
    HelpSvg,
    ToolbarLabel
  })
}), templateOnly());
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
/**
 * The menu of a horizontal toolbar is in reverse order, so the toolbar
 * moves the focus with Up, Down, Home, and End itself.
 */
const REVERSED = getTabsterAttribute({
  mover: {
    direction: MoverDirections.Vertical,
    memorizeCurrent: true
  },
  focusable: {
    ignoreKeydown: {
      ArrowUp: true,
      ArrowDown: true,
      Home: true,
      End: true
    }
  }
}, true);
const TOGGLE = ".nvp__toolbar__labels-toggle";
/**
 * Down moves the focus to the previous control in the DOM,
 * because the menu shows the last control at the top.
 */
const REVERSED_KEYS = {
  ArrowDown: index => Math.max(index - 1, 0),
  ArrowUp: (index, last) => Math.min(index + 1, last),
  Home: (_index, last) => last,
  End: () => 0
};
function focusInReverse(element, event) {
  const move = REVERSED_KEYS[event.key];
  if (!move || !(event.target instanceof HTMLElement)) return;
  const controls = Array.from(element.querySelectorAll("button, a[href]")).filter(control => !control.matches(":disabled") && control.checkVisibility());
  const index = controls.indexOf(event.target);
  if (index === -1) return;
  event.preventDefault();
  controls[move(index, controls.length - 1)]?.focus();
}
class Toolbar extends Component {
  static {
    g(this.prototype, "labelsShown", [tracked], function () {
      return false;
    });
  }
  #labelsShown = (i(this, "labelsShown"), void 0);
  static {
    g(this.prototype, "autoVertical", [tracked], function () {
      return false;
    });
  }
  #autoVertical = (i(this, "autoVertical"), void 0);
  get isVertical() {
    return this.labelsShown || this.isVerticalWithoutLabels;
  }
  get isVerticalWithoutLabels() {
    if (this.args.orientation === "auto") return this.autoVertical;
    return this.args.orientation === "vertical";
  }
  /**
  * The menu of a horizontal toolbar shows the right end of the row at the top,
  * next to the corner where the menu opens.
  * The menu of a vertical toolbar keeps the order of the column.
  */
  get isReversed() {
    return this.labelsShown && !this.isVerticalWithoutLabels;
  }
  get tabster() {
    if (this.isReversed) return REVERSED;
    return this.isVertical ? VERTICAL : HORIZONTAL;
  }
  toggleLabels = () => this.showLabels(!this.labelsShown);
  #element;
  /**
  * Where the parts were before the labels changed.
  */
  #first;
  showLabels(shown) {
    if (shown === this.labelsShown) return;
    if (this.#element) this.#first = measure(this.#element);
    this.labelsShown = shown;
  }
  /**
  * A modifier runs after the render changed the layout, and before the next frame.
  */
  animate = modifier((element, [labelsShown]) => {
    const first = this.#first;
    this.#element = element;
    this.#first = undefined;
    if (first) play(element, first, labelsShown);
  });
  /**
  * The container query only sets `--toolbar-auto`.
  * The toolbar reads it here, so that aria-orientation
  * and the arrow keys always match the layout.
  */
  followContainer = modifier((element, [orientation]) => {
    const parent = element.parentElement;
    if (orientation !== "auto" || !parent) return;
    /**
    * 0 until the toolbar was vertical once.
    */
    let columnHeight = 0;
    const update = () => {
      if (this.labelsShown) return;
      if (element.getAttribute("aria-orientation") === "vertical") {
        columnHeight = element.offsetHeight;
      }
      const narrow = getComputedStyle(element).getPropertyValue("--toolbar-auto").trim();
      const fits = columnHeight <= parent.clientHeight;
      const vertical = narrow === "vertical" && fits;
      if (vertical !== this.autoVertical) this.autoVertical = vertical;
    };
    const observer = new ResizeObserver(update);
    observer.observe(parent);
    observer.observe(element);
    return () => observer.disconnect();
  });
  /**
  * The labels are a help for the next action, not a mode:
  * an action, Escape, or a tap outside of the toolbar hides them.
  */
  hideLabelsAfterAction = modifier(element => {
    const onClick = event => {
      if (!this.labelsShown) return;
      if (!(event.target instanceof Element)) return;
      if (event.target.closest(TOGGLE)) return;
      if (!event.target.closest("button, a")) return;
      this.showLabels(false);
    };
    const onKeydown = event => {
      if (this.isReversed) focusInReverse(element, event);
      if (!this.labelsShown || event.key !== "Escape") return;
      this.showLabels(false);
      element.querySelector(TOGGLE)?.focus();
    };
    const onOutside = event => {
      if (!this.labelsShown) return;
      if (event.target instanceof Node && element.contains(event.target)) return;
      this.showLabels(false);
    };
    element.addEventListener("click", onClick);
    element.addEventListener("keydown", onKeydown);
    document.addEventListener("pointerdown", onOutside, true);
    return () => {
      element.removeEventListener("click", onClick);
      element.removeEventListener("keydown", onKeydown);
      document.removeEventListener("pointerdown", onOutside, true);
    };
  });
  static {
    setComponentTemplate(precompileTemplate("<div class=\"nvp__toolbar\" role=\"toolbar\" aria-orientation={{if this.isVertical \"vertical\" \"horizontal\"}} data-tabster={{this.tabster}} data-reversed={{this.isReversed}} data-orientation={{@orientation}} data-labels={{this.labelsShown}} {{this.hideLabelsAfterAction}} {{this.followContainer @orientation}} {{this.animate this.labelsShown}} ...attributes>\n  <span class=\"nvp__toolbar__background\"></span>\n  {{yield (hash Label=ToolbarLabel LabelsToggle=(component LabelsToggle pressed=this.labelsShown onClick=this.toggleLabels))}}\n</div>", {
      strictMode: true,
      scope: () => ({
        hash,
        ToolbarLabel,
        LabelsToggle
      })
    }), this);
  }
}

export { LabelsToggle, Toolbar, ToolbarLabel };
//# sourceMappingURL=component.js.map
