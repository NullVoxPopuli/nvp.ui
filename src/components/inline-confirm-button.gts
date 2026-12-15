import "./variables.css";
import "./focus.css";
import "./-private/kbd-hints.css";
import "./inline-confirm-button.css";

import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { assert } from "@ember/debug";
import { isDestroying, registerDestructor } from "@ember/destroyable";
import { uniqueId } from "@ember/helper";
import { buildWaiter } from "@ember/test-waiters";

import { modifier } from "ember-modifier";
import { getPromiseState } from "reactiveweb/get-promise-state";
import { getModalizer, getTabster, getTabsterAttribute, MoverDirections } from "tabster";

import { reducedMotion, scaleOf } from "./-private/animations.ts";
import { Button } from "./button.gts";
import { ButtonGroup } from "./button-group.gts";
import { Key } from "./keys.gts";

import type { Signature as ButtonSignature } from "./button.gts";
import type Owner from "@ember/owner";

export interface Signature {
  /**
   * The first-state `<button>`, provided by `<Button>`.
   */
  Element: ButtonSignature["Element"];
  Args: {
    /**
     * Runs when the user clicks the confirm button.
     *
     * If it returns a promise, both buttons are disabled
     * and `@pendingLabel` shows until the promise settles.
     *
     * After success, `@successLabel` shows for a moment,
     * then the first state comes back.
     * A rejected promise brings back the first state at once:
     * handle the error in `@onConfirm`.
     */
    onConfirm: () => unknown;

    /**
     * The accessible name of the first-state button.
     *
     * Use it when the button shows only an icon.
     */
    label?: string;

    /**
     * The text of the confirm button. Default: "Confirm".
     */
    confirmLabel?: string;

    /**
     * The text of the cancel button. Default: "Cancel".
     */
    cancelLabel?: string;

    /**
     * The text that replaces "confirm:" in the tab above the confirm step
     * while `@onConfirm` runs. Default: "Working…".
     *
     * Screen readers announce it.
     */
    pendingLabel?: string;

    /**
     * The text that replaces "confirm:" in the tab after `@onConfirm` succeeds.
     * Default: "Done".
     *
     * Screen readers announce it.
     */
    successLabel?: string;

    /**
     * Milliseconds before the confirm step goes back to the first state.
     * Default: 5000.
     *
     * The time stops while the focus or the pointer is in the confirm step.
     */
    timeout?: number;

    /**
     * Which edge of the first-state button the confirm step lines up with.
     * Default: "end".
     *
     * The confirm step unfolds away from this edge,
     * over the content next to it, so nothing next to it moves.
     * If there is no room on that side, it unfolds the other way.
     */
    align?: "start" | "end";

    /**
     * What colors to make the first-state button.
     */
    variant?: ButtonSignature["Args"]["variant"];

    /**
     * What colors to make the confirm button. Default: "danger".
     */
    confirmVariant?: ButtonSignature["Args"]["variant"];

    /**
     * Why the first-state button is disabled.
     * See `Button`.
     */
    disabled?: ButtonSignature["Args"]["disabled"];

    /**
     * A short hint on hover and on keyboard focus of the first-state button.
     */
    tooltip?: ButtonSignature["Args"]["tooltip"];
  };
  Blocks: {
    /**
     * The content of the first-state button: text, an icon, or both.
     */
    default: [];
  };
}

const DEFAULT_TIMEOUT = 5000;

/**
 * Long enough to read "Done", short enough to not be in the way.
 */
const SUCCESS_DURATION = 1000;

/**
 * How long "please confirm or cancel" shows after a click on the copy.
 */
const NUDGE_DURATION = 2000;

let instances = 0;

const supportsAnchors = () => CSS.supports("anchor-name: --nvp-inline-confirm-button");
const SLIDE_DURATION = 220;

/**
 * Tests wait for the confirm step to slide back under the copy.
 */
const closing = buildWaiter("nvp.ui:inline-confirm-button-close");

type Side = "start" | "end";

/**
 * The box the confirm step can show in:
 * the nearest ancestor that clips its overflow, or else the viewport.
 */
function visibleBounds(element: HTMLElement) {
  let parent = element.parentElement;

  while (parent && parent !== document.body) {
    if (getComputedStyle(parent).overflowX !== "visible") {
      const rect = parent.getBoundingClientRect();

      return { left: rect.left, right: rect.right };
    }

    parent = parent.parentElement;
  }

  return { left: 0, right: document.documentElement.clientWidth };
}

/**
 * The preferred side, unless the other side hides less of the confirm step.
 */
function sideThatFits(anchor: HTMLElement, width: number, preferred: Side): Side {
  const rtl = getComputedStyle(anchor).direction === "rtl";
  const box = anchor.getBoundingClientRect();
  const bounds = visibleBounds(anchor);

  const hidden = (side: Side) => {
    const onRight = (side === "end") !== rtl;
    const left = onRight ? box.right - width : box.left;

    return Math.max(0, bounds.left - left) + Math.max(0, left + width - bounds.right);
  };

  const other = preferred === "end" ? "start" : "end";

  return hidden(other) < hidden(preferred) ? other : preferred;
}

/**
 * The confirm step starts as wide as the copy of the first-state button,
 * and grows to its full width, so its background, corners and shadow
 * grow with it. The confirm and cancel buttons slide out from under the
 * copy at the same speed.
 *
 * `data-sliding` clips the step sideways, keeps its content on the side
 * of the copy, and hides the focus ring until the buttons are in place.
 *
 * Returns the animations, so that a cancel can play them back.
 */
function slideOut(element: HTMLElement, echo: HTMLElement): Animation[] {
  if (reducedMotion()) return [];

  const rtl = getComputedStyle(element).direction === "rtl";
  const onRight = (element.dataset["side"] === "end") !== rtl;
  const scale = scaleOf(element);
  const full = element.getBoundingClientRect().width / scale;
  const echoBox = echo.getBoundingClientRect();
  const echoWidth = echoBox.width / scale;
  const hidden = Math.max(0, full - echoWidth);
  /**
   * Played back to the start, the step keeps its first keyframe until it goes away.
   */
  const timing: KeyframeAnimationOptions = {
    duration: SLIDE_DURATION,
    easing: "cubic-bezier(0.2, 0, 0, 1)",
    fill: "backwards",
  };

  /**
   * Each button is clipped at the inner edge of the copy, so it shows
   * only after it comes out from under the copy. The copy can be see-through,
   * for example a bare icon button, so being behind it is not enough.
   * The measures come before the width changes.
   */
  const options = Array.from(
    element.querySelectorAll<HTMLElement>("[data-confirm], [data-cancel]"),
    (option) => {
      const box = option.getBoundingClientRect();

      const under = onRight ? box.right - echoBox.left : echoBox.right - box.left;

      return { option, under: under / scale };
    },
  );

  element.dataset["sliding"] = "";

  const grow = element.animate(
    [
      { width: `${echoWidth}px`, filter: "drop-shadow(0px 0px 0px rgba(0, 0, 0, 0))" },
      { width: `${full}px`, filter: getComputedStyle(element).filter },
    ],
    timing,
  );

  const clip = (px: number) =>
    onRight ? `inset(-1rem ${px}px -1rem -1rem)` : `inset(-1rem -1rem -1rem ${px}px)`;

  const animations = [grow];

  for (const { option, under } of options) {
    animations.push(
      option.animate(
        [
          { translate: `${onRight ? hidden : -hidden}px 0`, clipPath: clip(under + hidden) },
          { translate: "0 0", clipPath: clip(under) },
        ],
        timing,
      ),
    );
  }

  return animations;
}

/**
 * In the confirm step, Tab and the arrow keys move between cancel and confirm, and wrap at the ends.
 */
const ARROWS = getTabsterAttribute(
  { mover: { direction: MoverDirections.Both, cyclic: true, tabbable: true } },
  true,
);

function isPromise(value: unknown): value is Promise<unknown> {
  return typeof (value as Promise<unknown> | undefined)?.then === "function";
}

export class InlineConfirmButton extends Component<Signature> {
  @tracked confirming = false;
  /**
   * The confirm step slides back under the copy, and then goes away.
   */
  @tracked closing = false;
  @tracked request: Promise<unknown> | undefined;
  @tracked nudged = false;

  trigger: HTMLButtonElement | undefined;

  /**
   * Anchor names are global, so each instance needs its own.
   */
  anchor = `--nvp-inline-confirm-button-${++instances}`;

  /**
   * The keyboard focus stays in the confirm step until the user answers.
   * The rest of the page stays readable for screen readers.
   */
  trap = getTabsterAttribute(
    { modalizer: { id: this.anchor, isTrapped: true, isOthersAccessible: true } },
    true,
  );
  group: HTMLElement | undefined;
  timer: ReturnType<typeof setTimeout> | undefined;
  /**
   * Separate from the timeout, so the pointer or the focus
   * in the confirm step does not stop it.
   */
  successTimer: ReturnType<typeof setTimeout> | undefined;
  nudgeTimer: ReturnType<typeof setTimeout> | undefined;
  pointerInside = false;
  returnFocus = false;
  slide: Animation[] = [];
  closeToken: unknown;

  constructor(owner: Owner, args: Signature["Args"]) {
    super(owner, args);
    registerDestructor(this, () => {
      this.stopTimers();
      this.endClose();
    });
  }

  get isOpen() {
    return this.confirming && !this.closing;
  }

  get isPending() {
    return this.request ? getPromiseState(this.request).isLoading : false;
  }

  get succeeded() {
    if (!this.request) return false;

    const state = getPromiseState(this.request);

    return !state.isLoading && !state.error;
  }

  get status() {
    if (this.isPending) return this.args.pendingLabel ?? "Working…";
    if (this.succeeded) return this.args.successLabel ?? "Done";
    if (this.nudged) return "please confirm or cancel";

    return "confirm:";
  }

  /**
   * The confirm button does nothing while the request runs,
   * and after it succeeds.
   */
  get locked() {
    return this.isPending || this.succeeded;
  }

  get confirmLabel() {
    return this.args.confirmLabel ?? "Confirm";
  }

  get cancelLabel() {
    return this.args.cancelLabel ?? "Cancel";
  }

  get confirmVariant() {
    return this.args.confirmVariant ?? "danger";
  }

  get align() {
    return this.args.align ?? "end";
  }

  startTimer = () => {
    this.stopTimer();
    this.timer = setTimeout(() => this.leave(), this.args.timeout ?? DEFAULT_TIMEOUT);
  };

  stopTimer = () => {
    clearTimeout(this.timer);
    this.timer = undefined;
  };

  stopTimers = () => {
    this.stopTimer();
    clearTimeout(this.successTimer);
    this.successTimer = undefined;
    clearTimeout(this.nudgeTimer);
    this.nudgeTimer = undefined;
  };

  /**
   * The focus goes back to the first-state button only if it was in the confirm step.
   *
   * After a timeout the focus is somewhere else, and it stays there.
   */
  leave = () => {
    this.stopTimers();

    if (this.closing) return;

    this.returnFocus = Boolean(this.group?.contains(document.activeElement));
    this.pointerInside = false;
    this.request = undefined;
    this.nudged = false;

    if (this.slide.length === 0) {
      this.confirming = false;

      return;
    }

    this.closing = true;
    this.closeToken = closing.beginAsync();
    this.turnSlide();
  };

  /**
   * Plays the slide the other way, from where it is now.
   */
  turnSlide() {
    if (this.group) this.group.dataset["sliding"] = "";

    for (const animation of this.slide) animation.reverse();

    this.watchSlide();
  }

  /**
   * Until the turn is ready, `finished` is still the promise of the last end,
   * which can be resolved already.
   */
  watchSlide() {
    const grow = this.slide[0];

    if (!grow) return;

    void grow.ready.then(() => grow.finished).then(this.slideEnded, () => {});
  }

  slideEnded = () => {
    const grow = this.slide[0];

    if (isDestroying(this) || grow?.playState !== "finished") return;

    if (grow.playbackRate > 0) {
      if (this.group) delete this.group.dataset["sliding"];

      return;
    }

    if (!this.closing) return;

    this.closing = false;
    this.confirming = false;
    this.endClose();
  };

  endClose() {
    if (this.closeToken === undefined) return;

    closing.endAsync(this.closeToken);
    this.closeToken = undefined;
  }

  ask = () => {
    if (this.args.disabled) return;

    /**
     * `setupTabster` from ember-primitives turns on the mover, not the modalizer.
     * Tabster reads `data-tabster` when the confirm step renders, so this comes first.
     */
    const tabster = getTabster(window);

    assert(
      "InlineConfirmButton needs Tabster to keep the focus in the confirm step. Call `setupTabster` from `ember-primitives/tabster` in the application route.",
      tabster,
    );

    getModalizer(tabster);

    /**
     * A click on the first-state button while the confirm step slides back
     * slides it out again, from where it is.
     */
    if (this.closing) {
      this.closing = false;
      this.endClose();
      this.turnSlide();
    }

    this.confirming = true;
    this.startTimer();
  };

  cancel = () => {
    if (this.isPending) return;

    this.leave();
  };

  /**
   * A press outside the confirm step cancels it, like a click outside a menu.
   * The press goes on to its target, and the focus goes there too,
   * not back to the first-state button.
   */
  handlePointerDownOutside = (event: PointerEvent) => {
    if (this.isPending) return;
    if (this.group?.contains(event.target as Node | null)) return;

    this.leave();
    this.returnFocus = false;
  };

  confirm = () => {
    if (this.locked) return;

    this.stopTimer();

    const result = this.args.onConfirm();
    const request = isPromise(result) ? result : Promise.resolve(result);

    /**
     * The confirm action often removes this component,
     * for example the row of a deleted file.
     * A cancel during the success message also ends this request.
     */
    const isCurrent = () => !isDestroying(this) && this.request === request;

    this.request = request;
    void request.then(
      () => {
        if (isCurrent()) this.successTimer = setTimeout(() => this.leave(), SUCCESS_DURATION);
      },
      () => {
        if (isCurrent()) this.leave();
      },
    );
  };

  /**
   * The copy is inert, so a click on it lands on the confirm step.
   * The user likely tried to click the first-state button again.
   */
  handleClick = (event: MouseEvent) => {
    if (this.locked || !this.group) return;
    if (event.target !== this.group) return;

    const echo = this.group.querySelector("[data-echo]")?.getBoundingClientRect();

    if (!echo) return;
    if (event.clientX < echo.left || event.clientX > echo.right) return;
    if (event.clientY < echo.top || event.clientY > echo.bottom) return;

    /**
     * A second click shakes the tab again.
     * The CSS animation fills `both`, so it is still on the tab after it ends.
     */
    if (this.nudged) {
      for (const animation of this.group.getAnimations({ subtree: true })) {
        if ((animation as CSSAnimation).animationName !== "nvp-inline-confirm-button-nudge")
          continue;

        animation.currentTime = 0;
        animation.play();
      }
    }

    this.nudged = true;
    clearTimeout(this.nudgeTimer);
    this.nudgeTimer = setTimeout(() => (this.nudged = false), NUDGE_DURATION);
  };

  handleKeydown = (event: KeyboardEvent) => {
    if (event.key !== "Escape") return;

    event.stopPropagation();
    this.cancel();
  };

  handlePointerEnter = () => {
    this.pointerInside = true;
    this.stopTimer();
  };

  handlePointerLeave = () => {
    this.pointerInside = false;
    this.resume();
  };

  handleFocusOut = (event: FocusEvent) => {
    if (this.group?.contains(event.relatedTarget as Node | null)) return;

    this.resume();
  };

  resume = () => {
    if (this.isPending || this.succeeded || this.pointerInside) return;
    if (this.group?.contains(document.activeElement)) return;

    this.startTimer();
  };

  /**
   * The confirm step is inert while it slides back, so the focus moves at once:
   * to the first-state button, or to the cancel button when the step opens again.
   */
  registerTrigger = modifier((element: HTMLButtonElement, [closing]: [boolean]) => {
    this.trigger = element;

    if (closing && this.returnFocus) {
      this.returnFocus = false;
      element.focus();
    } else if (
      !closing &&
      this.confirming &&
      this.group &&
      !this.group.contains(document.activeElement)
    ) {
      this.group.querySelector<HTMLElement>("[data-cancel]")?.focus();
    }
  });

  /**
   * The cancel button takes the focus, not the confirm button.
   *
   * A second press of Enter or Space, or a quick double click,
   * then does nothing destructive.
   *
   * When the confirm step goes away, Glimmer has already shown the first-state button,
   * so it can take the focus back.
   *
   * The side is set here, not in the template,
   * because it depends on the room around the button.
   */
  registerGroup = modifier((element: HTMLElement) => {
    this.group = element;

    /**
     * In the top layer, the confirm step is on top of everything near it,
     * and no ancestor clips it. CSS anchor positioning keeps it on the
     * first-state button. Without anchor positioning it stays in the page.
     */
    if (supportsAnchors() && this.trigger?.parentElement) {
      this.trigger.parentElement.style.setProperty("anchor-name", this.anchor);
      element.style.setProperty("position-anchor", this.anchor);
      element.showPopover();
    } else {
      element.removeAttribute("popover");
    }

    const echo = element.querySelector<HTMLElement>("[data-echo]");

    if (this.trigger && echo) {
      element.dataset["side"] = sideThatFits(
        this.trigger.parentElement ?? this.trigger,
        element.getBoundingClientRect().width,
        this.align,
      );
      this.slide = slideOut(element, echo);
      this.watchSlide();
    }

    element.addEventListener("keydown", this.handleKeydown);
    element.addEventListener("click", this.handleClick);
    element.addEventListener("focusin", this.stopTimer);
    element.addEventListener("focusout", this.handleFocusOut);
    element.addEventListener("pointerenter", this.handlePointerEnter);
    element.addEventListener("pointerleave", this.handlePointerLeave);
    document.addEventListener("pointerdown", this.handlePointerDownOutside, true);
    element.querySelector<HTMLElement>("[data-cancel]")?.focus();

    return () => {
      element.removeEventListener("keydown", this.handleKeydown);
      element.removeEventListener("click", this.handleClick);
      element.removeEventListener("focusin", this.stopTimer);
      element.removeEventListener("focusout", this.handleFocusOut);
      element.removeEventListener("pointerenter", this.handlePointerEnter);
      element.removeEventListener("pointerleave", this.handlePointerLeave);
      document.removeEventListener("pointerdown", this.handlePointerDownOutside, true);
      this.group = undefined;
      this.slide = [];

      if (this.returnFocus && this.trigger?.isConnected) {
        this.trigger.focus();
      }

      this.returnFocus = false;
    };
  });

  <template>
    <span
      class="nvp__inline-confirm-button"
      data-align={{this.align}}
      data-confirming={{this.isOpen}}
      data-tabster={{if this.isOpen this.trap}}
    >
      <Button
        class="nvp__inline-confirm-button__trigger"
        aria-label={{@label}}
        ...attributes
        @variant={{@variant}}
        @disabled={{@disabled}}
        @tooltip={{@tooltip}}
        @onClick={{this.ask}}
        {{this.registerTrigger this.closing}}
      >
        {{yield}}
      </Button>

      {{#if this.confirming}}
        {{#let (uniqueId) as |echoId|}}
          {{! The copy of the first-state button names the group,
              so screen readers read "Delete file, group, Cancel, button". }}
          <ButtonGroup
            class="nvp__inline-confirm-button__confirm"
            data-tabster={{ARROWS}}
            aria-labelledby={{echoId}}
            aria-busy={{if this.isPending "true"}}
            data-pending={{this.isPending}}
            data-succeeded={{this.succeeded}}
            data-nudged={{this.nudged}}
            data-side={{this.align}}
            data-closing={{this.closing}}
            inert={{this.closing}}
            popover="manual"
            {{this.registerGroup}}
          >
            <Button
              id={{echoId}}
              class="nvp__inline-confirm-button__echo"
              aria-label={{@label}}
              aria-hidden="true"
              inert
              {{! Tabster ignores inert when it wraps the focus, but not tabindex. }}
              tabindex="-1"
              data-echo
              @variant={{@variant}}
            >
              {{yield}}
            </Button>
            {{! Confirm is the farthest from the copy, where the first click was. }}
            <Button
              class="nvp__inline-confirm-button__action"
              aria-disabled={{if this.isPending "true"}}
              data-cancel
              @onClick={{this.cancel}}
            >
              {{this.cancelLabel}}
            </Button>
            <Button
              class="nvp__inline-confirm-button__action"
              aria-disabled={{if this.locked "true"}}
              data-confirm
              @variant={{this.confirmVariant}}
              @onClick={{this.confirm}}
            >
              {{this.confirmLabel}}
            </Button>
            {{! The hints are inside the group, behind its buttons. }}
            <div class="nvp__kbd-hints nvp__inline-confirm-button__kbd-hints" aria-hidden="true">
              press
              <Key>esc</Key>
              to cancel
            </div>
            <div
              class="nvp__kbd-hints nvp__inline-confirm-button__tab"
              aria-live="polite"
            >{{this.status}}</div>
          </ButtonGroup>
        {{/let}}
      {{/if}}
    </span>
  </template>
}
