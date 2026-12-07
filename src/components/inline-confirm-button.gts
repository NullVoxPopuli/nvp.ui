import "./variables.css";
import "./focus.css";
import "./-private/kbd-hints.css";
import "./inline-confirm-button.css";

import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { isDestroying, registerDestructor } from "@ember/destroyable";
import { uniqueId } from "@ember/helper";

import { modifier } from "ember-modifier";
import { getPromiseState } from "reactiveweb/get-promise-state";
import { type TabsterMoveFocusEvent, TabsterMoveFocusEventName } from "tabster";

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
 */
function slideOut(element: HTMLElement, echo: HTMLElement) {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

  const rtl = getComputedStyle(element).direction === "rtl";
  const onRight = (element.dataset["side"] === "end") !== rtl;
  const full = element.getBoundingClientRect().width;
  const echoBox = echo.getBoundingClientRect();
  const hidden = Math.max(0, full - echoBox.width);
  const timing = { duration: SLIDE_DURATION, easing: "cubic-bezier(0.2, 0, 0, 1)" };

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

      return { option, under: onRight ? box.right - echoBox.left : echoBox.right - box.left };
    },
  );

  element.dataset["sliding"] = "";

  const grow = element.animate(
    [
      { width: `${echoBox.width}px`, filter: "drop-shadow(0px 0px 0px rgba(0, 0, 0, 0))" },
      { width: `${full}px`, filter: getComputedStyle(element).filter },
    ],
    timing,
  );

  const clip = (px: number) =>
    onRight ? `inset(-1rem ${px}px -1rem -1rem)` : `inset(-1rem -1rem -1rem ${px}px)`;

  for (const { option, under } of options) {
    option.animate(
      [
        { translate: `${onRight ? hidden : -hidden}px 0`, clipPath: clip(under + hidden) },
        { translate: "0 0", clipPath: clip(under) },
      ],
      timing,
    );
  }

  const done = () => delete element.dataset["sliding"];

  void grow.finished.then(done, done);
}

/**
 * 1 for the next button, -1 for the one before, or undefined for other keys.
 * In right-to-left text, the left arrow points to the next button.
 */
function focusStep(event: KeyboardEvent): 1 | -1 | undefined {
  if (event.altKey || event.ctrlKey || event.metaKey) return;

  const rtl = event.target instanceof Element && getComputedStyle(event.target).direction === "rtl";

  switch (event.key) {
    case "Tab":
      return event.shiftKey ? -1 : 1;
    case "ArrowDown":
      return 1;
    case "ArrowUp":
      return -1;
    case "ArrowRight":
      return rtl ? -1 : 1;
    case "ArrowLeft":
      return rtl ? 1 : -1;
  }
}

function isPromise(value: unknown): value is Promise<unknown> {
  return typeof (value as Promise<unknown> | undefined)?.then === "function";
}

export class InlineConfirmButton extends Component<Signature> {
  @tracked confirming = false;
  @tracked request: Promise<unknown> | undefined;
  @tracked nudged = false;

  trigger: HTMLButtonElement | undefined;

  /**
   * Anchor names are global, so each instance needs its own.
   */
  anchor = `--nvp-inline-confirm-button-${++instances}`;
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

  constructor(owner: Owner, args: Signature["Args"]) {
    super(owner, args);
    registerDestructor(this, () => this.stopTimers());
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
    this.returnFocus = Boolean(this.group?.contains(document.activeElement));
    this.pointerInside = false;
    this.request = undefined;
    this.nudged = false;
    this.confirming = false;
  };

  ask = () => {
    if (this.args.disabled) return;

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
     * A new value each time, so a second click shakes the tab again.
     */
    this.nudged = false;
    clearTimeout(this.nudgeTimer);
    requestAnimationFrame(() => {
      if (isDestroying(this) || !this.confirming) return;

      this.nudged = true;
      this.nudgeTimer = setTimeout(() => (this.nudged = false), NUDGE_DURATION);
    });
  };

  handleKeydown = (event: KeyboardEvent) => {
    if (event.key === "Escape") {
      event.stopPropagation();
      this.cancel();

      return;
    }

    const step = focusStep(event);

    if (!step || !this.group) return;

    /**
     * The keyboard focus stays in the confirm step until the user answers,
     * so Tab and the arrows move between cancel and confirm, and wrap.
     */
    event.preventDefault();

    const buttons = Array.from(
      this.group.querySelectorAll<HTMLElement>("[data-cancel], [data-confirm]"),
    );
    const index = buttons.indexOf(document.activeElement as HTMLElement);
    const next = (index + step + buttons.length) % buttons.length;

    buttons[next]?.focus();
  };

  /**
   * With `setupTabster` from ember-primitives, Tabster moves the focus on Tab
   * and stops the keydown before it gets here. A canceled move event
   * leaves the Tab key to handleKeydown.
   */
  handleTabsterMove = (event: TabsterMoveFocusEvent) => {
    const target = event.detail.relatedEvent?.target as Node | null | undefined;

    if (target && this.group?.contains(target)) event.preventDefault();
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

  registerTrigger = modifier((element: HTMLButtonElement) => {
    this.trigger = element;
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
      slideOut(element, echo);
    }

    element.addEventListener("keydown", this.handleKeydown);
    element.addEventListener("click", this.handleClick);
    element.addEventListener("focusin", this.stopTimer);
    element.addEventListener("focusout", this.handleFocusOut);
    element.addEventListener("pointerenter", this.handlePointerEnter);
    element.addEventListener("pointerleave", this.handlePointerLeave);
    document.addEventListener("pointerdown", this.handlePointerDownOutside, true);
    document.addEventListener(TabsterMoveFocusEventName, this.handleTabsterMove, true);
    element.querySelector<HTMLElement>("[data-cancel]")?.focus();

    return () => {
      element.removeEventListener("keydown", this.handleKeydown);
      element.removeEventListener("click", this.handleClick);
      element.removeEventListener("focusin", this.stopTimer);
      element.removeEventListener("focusout", this.handleFocusOut);
      element.removeEventListener("pointerenter", this.handlePointerEnter);
      element.removeEventListener("pointerleave", this.handlePointerLeave);
      document.removeEventListener("pointerdown", this.handlePointerDownOutside, true);
      document.removeEventListener(TabsterMoveFocusEventName, this.handleTabsterMove, true);
      this.group = undefined;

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
      data-confirming={{this.confirming}}
    >
      <Button
        class="nvp__inline-confirm-button__trigger"
        aria-label={{@label}}
        ...attributes
        @variant={{@variant}}
        @disabled={{@disabled}}
        @tooltip={{@tooltip}}
        @onClick={{this.ask}}
        {{this.registerTrigger}}
      >
        {{yield}}
      </Button>

      {{#if this.confirming}}
        {{#let (uniqueId) as |echoId|}}
          {{! The copy of the first-state button names the group,
              so screen readers read "Delete file, group, Cancel, button". }}
          <ButtonGroup
            class="nvp__inline-confirm-button__confirm"
            aria-labelledby={{echoId}}
            aria-busy={{if this.isPending "true"}}
            data-pending={{this.isPending}}
            data-succeeded={{this.succeeded}}
            data-nudged={{this.nudged}}
            data-side={{this.align}}
            popover="manual"
            {{this.registerGroup}}
          >
            <Button
              id={{echoId}}
              class="nvp__inline-confirm-button__echo"
              aria-label={{@label}}
              aria-hidden="true"
              inert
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
