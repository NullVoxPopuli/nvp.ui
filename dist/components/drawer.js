import "./drawer.css"
import '../variables-C-wD4isD.js';
import '../focus-B2C8uXTW.js';
import 'ember-mobile-drawer/styles.css';
import Component from '@glimmer/component';
import { tracked, cached } from '@glimmer/tracking';
import { uniqueId } from '@ember/helper';
import CloseSvg from '@material-symbols/svg-600/outlined/close.svg';
import { springPresets, MobileDrawer } from 'ember-mobile-drawer';
import { modifier } from 'ember-modifier';
import { durationScale } from './-private/animations.js';
import { Icon } from './-private/icon.js';
import { Button } from './button.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import { g, i, n } from 'decorator-transforms/runtime';

;

/**
 * ember-mobile-drawer is closed at the snap point `0`, which is always the first one here.
 */
const CLOSED = 0;
const FIRST_OPEN = 1;
const DEFAULT_SNAP_POINTS = ["content"];
/**
 * A spring cannot have a duration of 0, so this is the shortest one.
 */
const MIN_DURATION_SCALE = 0.01;
const isBottom = placement => (placement ?? "bottom") === "bottom";
const isTop = placement => placement === "top";
class DrawerState {
  static {
    g(this.prototype, "snapPoint", [tracked]);
  }
  #snapPoint = (i(this, "snapPoint"), void 0);
  constructor(open) {
    this.snapPoint = open ? FIRST_OPEN : CLOSED;
  }
}
class DrawerContent extends Component {
  #element;
  /**
  * In the top layer, a `transform`, an `overflow` or a `z-index` around the drawer
  * does not change where it shows.
  *
  * The drawer joins the top layer again on each open,
  * so that it is in front of a dialog that opened before it.
  *
  * An element that is not on the page yet cannot join the top layer.
  * That happens when the content renders first, and is attached later.
  */
  topLayer = modifier((element, [isOpen]) => {
    this.#element = element;
    if (isOpen && element.matches(":popover-open")) element.hidePopover();
    if (element.isConnected && !element.matches(":popover-open")) element.showPopover();
  });
  get snapPoints() {
    return [0, ...(this.args.snapPoints ?? DEFAULT_SNAP_POINTS)];
  }
  static {
    n(this.prototype, "snapPoints", [cached]);
  }
  get hasManySnapPoints() {
    return this.snapPoints.length > 2;
  }
  /**
  * The spring of ember-mobile-drawer, with the `--duration-scale` of the page.
  * It reads the scale again on each open and close.
  */
  get spring() {
    const {
      stiffness,
      damping,
      mass
    } = springPresets.default;
    const scale = this.args.snapPoint >= CLOSED && this.#element ? Math.max(durationScale(this.#element), MIN_DURATION_SCALE) : 1;
    return {
      stiffness: stiffness / scale ** 2,
      damping: damping / scale,
      mass
    };
  }
  static {
    setComponentTemplate(precompileTemplate("{{#let (uniqueId) as |titleId|}}\n  <MobileDrawer class=\"nvp__drawer\" popover=\"manual\" aria-labelledby={{titleId}} @placement={{@placement}} @snapPoints={{this.snapPoints}} @activeSnapPoint={{@snapPoint}} @onSnapPointChange={{@onSnapPointChange}} @onClose={{@onClose}} @spring={{this.spring}} {{this.topLayer @isOpen}} ...attributes as |drawer|>\n    <div class=\"nvp__drawer__top\" data-mobile-drawer-pinned {{drawer.handle}}>\n      {{#if (isBottom @placement)}}\n        {{#if this.hasManySnapPoints}}\n          <drawer.Grabber class=\"nvp__drawer__grabber\" />\n        {{else}}\n          <div class=\"nvp__drawer__grabber\"></div>\n        {{/if}}\n      {{/if}}\n\n      <div class=\"nvp__drawer__title-bar\">\n        <h2 id={{titleId}} class=\"nvp__drawer__title\">{{@title}}</h2>\n\n        <Button @variant=\"bare\" @onClick={{@close}} class=\"nvp__drawer__close\" aria-label={{if @closeLabel @closeLabel \"Close\"}}>\n          <Icon @svg={{CloseSvg}} width=\"16\" height=\"16\" />\n        </Button>\n      </div>\n    </div>\n\n    <div class=\"nvp__drawer__body\">\n      {{yield (hash close=@close)}}\n    </div>\n\n    <div class=\"nvp__drawer__bottom\" data-mobile-drawer-pinned>\n      {{#if (has-block \"footer\")}}\n        <div class=\"nvp__drawer__footer\">\n          {{yield (hash close=@close) to=\"footer\"}}\n        </div>\n      {{/if}}\n\n      {{#if (isTop @placement)}}\n        {{#if this.hasManySnapPoints}}\n          <drawer.Grabber class=\"nvp__drawer__grabber\" />\n        {{else}}\n          <div class=\"nvp__drawer__grabber\" {{drawer.handle}}></div>\n        {{/if}}\n      {{/if}}\n    </div>\n  </MobileDrawer>\n{{/let}}", {
      strictMode: true,
      scope: () => ({
        uniqueId,
        MobileDrawer,
        isBottom,
        Button,
        Icon,
        CloseSvg,
        isTop
      })
    }), this);
  }
}
/**
 * A modal panel that slides in from an edge of the screen,
 * with a title bar, a body and an optional footer.
 * A swipe moves it between its snap points, and closes it.
 *
 * It is a styled `MobileDrawer` from ember-mobile-drawer,
 * and its block gives the same values as the block of `Dialog`.
 */
class Drawer extends Component {
  #trigger;
  /**
  * A new value of `@open` replaces the state.
  */
  get state() {
    return new DrawerState(this.args.open ?? false);
  }
  static {
    n(this.prototype, "state", [cached]);
  }
  get isOpen() {
    return this.state.snapPoint !== CLOSED;
  }
  open = () => {
    if (!this.isOpen) this.state.snapPoint = FIRST_OPEN;
  };
  close = () => {
    this.state.snapPoint = CLOSED;
  };
  moveTo = snapPoint => {
    this.state.snapPoint = snapPoint;
  };
  /**
  * ember-mobile-drawer returns the focus to the element that had it.
  * Safari does not focus a button on a click, so there that is not the trigger.
  */
  handleClose = () => {
    this.#trigger?.focus({
      preventScroll: true
    });
    this.args.onClose?.();
  };
  focusOnClose = modifier(element => {
    this.#trigger = element;
    return () => {
      this.#trigger = undefined;
    };
  });
  static {
    setComponentTemplate(precompileTemplate("{{yield (hash isOpen=this.isOpen open=this.open close=this.close focusOnClose=this.focusOnClose Drawer=(component DrawerContent isOpen=this.isOpen snapPoint=this.state.snapPoint onSnapPointChange=this.moveTo onClose=this.handleClose close=this.close))}}", {
      strictMode: true,
      scope: () => ({
        DrawerContent
      })
    }), this);
  }
}

export { Drawer };
//# sourceMappingURL=drawer.js.map
