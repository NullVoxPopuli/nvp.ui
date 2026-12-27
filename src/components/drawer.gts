import "./variables.css";
import "./focus.css";
import "ember-mobile-drawer/styles.css";
import "./drawer.css";

import Component from "@glimmer/component";
import { cached, tracked } from "@glimmer/tracking";
import { uniqueId } from "@ember/helper";

import CloseSvg from "@material-symbols/svg-600/outlined/close.svg";
import { MobileDrawer, springPresets } from "ember-mobile-drawer";
import { modifier } from "ember-modifier";

import { durationScale } from "./-private/animations.ts";
import { Icon } from "./-private/icon.gts";
import { Button } from "./button.gts";

import type { ModifierLike, WithBoundArgs } from "@glint/template";
import type { Placement, SnapPoint } from "ember-mobile-drawer";

export type { Placement as DrawerPlacement, SnapPoint as DrawerSnapPoint };

/**
 * ember-mobile-drawer is closed at the snap point `0`, which is always the first one here.
 */
const CLOSED = 0;
const FIRST_OPEN = 1;

const DEFAULT_SNAP_POINTS: readonly SnapPoint[] = ["content"];

/**
 * A spring cannot have a duration of 0, so this is the shortest one.
 */
const MIN_DURATION_SCALE = 0.01;

const isBottom = (placement: Placement | undefined) => (placement ?? "bottom") === "bottom";
const isTop = (placement: Placement | undefined) => placement === "top";

class DrawerState {
  @tracked snapPoint: number;

  constructor(open: boolean) {
    this.snapPoint = open ? FIRST_OPEN : CLOSED;
  }
}

export interface DrawerContentSignature {
  /**
   * The root of the drawer, which covers the viewport and has `role="dialog"`.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The text of the heading in the title bar.
     *
     * The heading is the accessible name of the drawer.
     */
    title: string;

    /**
     * The edge of the screen that the drawer comes from. Default: `"bottom"`.
     */
    placement?: Placement;

    /**
     * How far the drawer can open: a number of pixels, a percentage of the screen,
     * or `"content"` for the size of its content.
     *
     * The drawer opens at the first one, and a drag moves it between them.
     * A drag can always close it, so `0` is not in the list. Default: `["content"]`.
     */
    snapPoints?: readonly SnapPoint[];

    /**
     * Accessible name of the close button. Default: `"Close"`.
     */
    closeLabel?: string;

    /**
     * @internal
     */
    isOpen: boolean;

    /**
     * @internal
     */
    snapPoint: number;

    /**
     * @internal
     */
    onSnapPointChange: (index: number) => void;

    /**
     * @internal
     */
    onClose: () => void;

    /**
     * @internal
     */
    close: () => void;
  };
  Blocks: {
    /**
     * The body of the drawer. It scrolls when it is too tall for the drawer.
     */
    default: [{ close: () => void }];

    /**
     * Actions at the bottom of the drawer, such as a `Button` that closes it.
     *
     * Without this block, the drawer has no footer.
     */
    footer: [{ close: () => void }];
  };
}

export interface Signature {
  Args: {
    /**
     * Opens or closes the drawer when the value changes.
     *
     * The drawer keeps its own state too,
     * so this value does not need to follow every open and close.
     */
    open?: boolean;

    /**
     * Called when the drawer starts to close, whatever closed it.
     */
    onClose?: () => void;
  };
  Blocks: {
    default: [
      {
        /**
         * True while the drawer is open.
         */
        isOpen: boolean;

        /**
         * Opens the drawer at its first snap point.
         */
        open: () => void;

        /**
         * Closes the drawer.
         */
        close: () => void;

        /**
         * Put this modifier on the button that opens the drawer.
         * Focus goes back to that button when the drawer closes.
         */
        focusOnClose: ModifierLike<{ Element: HTMLElement }>;

        /**
         * The styled drawer, with a title bar, a body and a footer.
         * Render it once.
         */
        Drawer: WithBoundArgs<
          typeof DrawerContent,
          "isOpen" | "snapPoint" | "onSnapPointChange" | "onClose" | "close"
        >;
      },
    ];
  };
}

class DrawerContent extends Component<DrawerContentSignature> {
  #element?: HTMLElement;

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
  topLayer = modifier((element: HTMLElement, [isOpen]: [boolean]) => {
    this.#element = element;

    if (isOpen && element.matches(":popover-open")) element.hidePopover();
    if (element.isConnected && !element.matches(":popover-open")) element.showPopover();
  });

  @cached
  get snapPoints(): SnapPoint[] {
    return [0, ...(this.args.snapPoints ?? DEFAULT_SNAP_POINTS)];
  }

  get hasManySnapPoints() {
    return this.snapPoints.length > 2;
  }

  /**
   * The spring of ember-mobile-drawer, with the `--duration-scale` of the page.
   * It reads the scale again on each open and close.
   */
  get spring() {
    const { stiffness, damping, mass } = springPresets.default;
    const scale =
      this.args.snapPoint >= CLOSED && this.#element
        ? Math.max(durationScale(this.#element), MIN_DURATION_SCALE)
        : 1;

    return { stiffness: stiffness / scale ** 2, damping: damping / scale, mass };
  }

  <template>
    {{#let (uniqueId) as |titleId|}}
      <MobileDrawer
        class="nvp__drawer"
        popover="manual"
        aria-labelledby={{titleId}}
        @placement={{@placement}}
        @snapPoints={{this.snapPoints}}
        @activeSnapPoint={{@snapPoint}}
        @onSnapPointChange={{@onSnapPointChange}}
        @onClose={{@onClose}}
        @spring={{this.spring}}
        {{this.topLayer @isOpen}}
        ...attributes
        as |drawer|
      >
        <div class="nvp__drawer__top" data-mobile-drawer-pinned {{drawer.handle}}>
          {{#if (isBottom @placement)}}
            {{#if this.hasManySnapPoints}}
              <drawer.Grabber class="nvp__drawer__grabber" />
            {{else}}
              <div class="nvp__drawer__grabber"></div>
            {{/if}}
          {{/if}}

          <div class="nvp__drawer__title-bar">
            <h2 id={{titleId}} class="nvp__drawer__title">{{@title}}</h2>

            <Button
              @variant="bare"
              @onClick={{@close}}
              class="nvp__drawer__close"
              aria-label={{if @closeLabel @closeLabel "Close"}}
            >
              <Icon @svg={{CloseSvg}} width="16" height="16" />
            </Button>
          </div>
        </div>

        <div class="nvp__drawer__body">
          {{yield (hash close=@close)}}
        </div>

        <div class="nvp__drawer__bottom" data-mobile-drawer-pinned>
          {{#if (has-block "footer")}}
            <div class="nvp__drawer__footer">
              {{yield (hash close=@close) to="footer"}}
            </div>
          {{/if}}

          {{#if (isTop @placement)}}
            {{#if this.hasManySnapPoints}}
              <drawer.Grabber class="nvp__drawer__grabber" />
            {{else}}
              <div class="nvp__drawer__grabber" {{drawer.handle}}></div>
            {{/if}}
          {{/if}}
        </div>
      </MobileDrawer>
    {{/let}}
  </template>
}

/**
 * A modal panel that slides in from an edge of the screen,
 * with a title bar, a body and an optional footer.
 * A swipe moves it between its snap points, and closes it.
 *
 * It is a styled `MobileDrawer` from ember-mobile-drawer,
 * and its block gives the same values as the block of `Dialog`.
 */
export class Drawer extends Component<Signature> {
  #trigger?: HTMLElement;

  /**
   * A new value of `@open` replaces the state.
   */
  @cached
  get state() {
    return new DrawerState(this.args.open ?? false);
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

  moveTo = (snapPoint: number) => {
    this.state.snapPoint = snapPoint;
  };

  /**
   * ember-mobile-drawer returns the focus to the element that had it.
   * Safari does not focus a button on a click, so there that is not the trigger.
   */
  handleClose = () => {
    this.#trigger?.focus({ preventScroll: true });
    this.args.onClose?.();
  };

  focusOnClose = modifier((element: HTMLElement) => {
    this.#trigger = element;

    return () => {
      this.#trigger = undefined;
    };
  });

  <template>
    {{yield
      (hash
        isOpen=this.isOpen
        open=this.open
        close=this.close
        focusOnClose=this.focusOnClose
        Drawer=(component
          DrawerContent
          isOpen=this.isOpen
          snapPoint=this.state.snapPoint
          onSnapPointChange=this.moveTo
          onClose=this.handleClose
          close=this.close
        )
      )
    }}
  </template>
}
