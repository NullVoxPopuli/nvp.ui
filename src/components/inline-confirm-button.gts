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
     * After that, the first state comes back.
     * A rejected promise also brings back the first state:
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
 * Room for the drop shadow and the hints around the confirm step,
 * which a clip would otherwise cut off.
 */
const SHADOW_ROOM = "2rem";

/**
 * The confirm step starts as only the copy of the first-state button.
 * The confirm and cancel buttons slide out from behind that copy,
 * while the clip opens at the same speed, so they seem to come out of the button.
 */
function slideOut(element: HTMLElement, echo: HTMLElement) {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

  const rtl = getComputedStyle(element).direction === "rtl";
  const onRight = (element.dataset["side"] === "end") !== rtl;
  const hidden = Math.max(
    0,
    element.getBoundingClientRect().width - echo.getBoundingClientRect().width,
  );
  const timing = { duration: SLIDE_DURATION, easing: "cubic-bezier(0.2, 0, 0, 1)" };

  /**
   * The sides stay clipped at the edges, so that no button shows past them
   * while it slides. The clip ends when the animation ends.
   */
  const room = SHADOW_ROOM;
  const from = onRight
    ? `inset(-${room} 0 -${room} ${hidden}px)`
    : `inset(-${room} ${hidden}px -${room} 0)`;
  const to = `inset(-${room} 0 -${room} 0)`;

  /**
   * The shadow fades in, so the clip does not cut it with a hard edge.
   */
  const shadow = getComputedStyle(element).filter;

  element.animate(
    [
      { clipPath: from, filter: "drop-shadow(0px 0px 0px rgba(0, 0, 0, 0))" },
      { clipPath: to, filter: shadow },
    ],
    timing,
  );

  /**
   * Each button is clipped at the inner edge of the copy, so it shows
   * only after it comes out from under the copy. The copy can be see-through,
   * for example a bare icon button, so being behind it is not enough.
   * The clip moves with the button at the same speed.
   */
  const echoBox = echo.getBoundingClientRect();

  for (const option of element.querySelectorAll<HTMLElement>("[data-confirm], [data-cancel]")) {
    const box = option.getBoundingClientRect();
    const under = onRight ? box.right - echoBox.left : echoBox.right - box.left;
    const clip = (px: number) =>
      onRight
        ? `inset(-${room} ${px}px -${room} -${room})`
        : `inset(-${room} -${room} -${room} ${px}px)`;

    option.animate(
      [
        { translate: `${onRight ? hidden : -hidden}px 0`, clipPath: clip(under + hidden) },
        { translate: "0 0", clipPath: clip(under) },
      ],
      timing,
    );
  }
}

function isPromise(value: unknown): value is Promise<unknown> {
  return typeof (value as Promise<unknown> | undefined)?.then === "function";
}

export class InlineConfirmButton extends Component<Signature> {
  @tracked confirming = false;
  @tracked request: Promise<unknown> | undefined;

  trigger: HTMLButtonElement | undefined;

  /**
   * Anchor names are global, so each instance needs its own.
   */
  anchor = `--nvp-inline-confirm-button-${++instances}`;
  group: HTMLElement | undefined;
  timer: ReturnType<typeof setTimeout> | undefined;
  pointerInside = false;
  returnFocus = false;

  constructor(owner: Owner, args: Signature["Args"]) {
    super(owner, args);
    registerDestructor(this, () => this.stopTimer());
  }

  get isPending() {
    return this.request ? getPromiseState(this.request).isLoading : false;
  }

  get status() {
    return this.isPending ? (this.args.pendingLabel ?? "Working…") : "confirm:";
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

  /**
   * The focus goes back to the first-state button only if it was in the confirm step.
   *
   * After a timeout the focus is somewhere else, and it stays there.
   */
  leave = () => {
    this.stopTimer();
    this.returnFocus = Boolean(this.group?.contains(document.activeElement));
    this.pointerInside = false;
    this.request = undefined;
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
    if (this.isPending) return;

    this.stopTimer();

    const result = this.args.onConfirm();

    if (!isPromise(result)) {
      this.leave();

      return;
    }

    /**
     * The confirm action often removes this component,
     * for example the row of a deleted file.
     */
    const settle = () => {
      if (!isDestroying(this)) this.leave();
    };

    this.request = result;
    void result.then(settle, settle);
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
    if (this.isPending || this.pointerInside) return;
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
    element.addEventListener("focusin", this.stopTimer);
    element.addEventListener("focusout", this.handleFocusOut);
    element.addEventListener("pointerenter", this.handlePointerEnter);
    element.addEventListener("pointerleave", this.handlePointerLeave);
    document.addEventListener("pointerdown", this.handlePointerDownOutside, true);
    element.querySelector<HTMLElement>("[data-cancel]")?.focus();

    return () => {
      element.removeEventListener("keydown", this.handleKeydown);
      element.removeEventListener("focusin", this.stopTimer);
      element.removeEventListener("focusout", this.handleFocusOut);
      element.removeEventListener("pointerenter", this.handlePointerEnter);
      element.removeEventListener("pointerleave", this.handlePointerLeave);
      document.removeEventListener("pointerdown", this.handlePointerDownOutside, true);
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
            <Button
              class="nvp__inline-confirm-button__action"
              aria-disabled={{if this.isPending "true"}}
              data-confirm
              @variant={{this.confirmVariant}}
              @onClick={{this.confirm}}
            >
              {{this.confirmLabel}}
            </Button>
            <Button
              class="nvp__inline-confirm-button__action"
              aria-disabled={{if this.isPending "true"}}
              data-cancel
              @onClick={{this.cancel}}
            >
              {{this.cancelLabel}}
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
