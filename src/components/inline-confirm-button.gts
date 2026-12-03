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
     * The question in the confirm step. Default: "Are you sure?".
     *
     * It is also the name of the group around the confirm and cancel buttons,
     * so screen readers read it when the focus moves into the confirm step.
     */
    question?: string;

    /**
     * The text of the confirm button. Default: "Confirm".
     */
    confirmLabel?: string;

    /**
     * The text of the cancel button. Default: "Cancel".
     */
    cancelLabel?: string;

    /**
     * The text that replaces the question while `@onConfirm` runs.
     * Default: "Working…".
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
const UNFOLD_DURATION = 180;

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
 * The confirm step starts as a clip of the first-state button,
 * and opens to its full width away from the side it lines up with.
 */
function unfold(element: HTMLElement, triggerWidth: number) {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

  const rtl = getComputedStyle(element).direction === "rtl";
  const onRight = (element.dataset["side"] === "end") !== rtl;
  const hidden = Math.max(0, element.getBoundingClientRect().width - triggerWidth);
  const from = onRight
    ? `inset(0 0 0 ${hidden}px round var(--radius))`
    : `inset(0 ${hidden}px 0 0 round var(--radius))`;

  element.animate([{ clipPath: from }, { clipPath: "inset(0 0 0 0 round var(--radius))" }], {
    duration: UNFOLD_DURATION,
    easing: "cubic-bezier(0.2, 0, 0, 1)",
  });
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

  get question() {
    return this.args.question ?? "Are you sure?";
  }

  get status() {
    return this.isPending ? (this.args.pendingLabel ?? "Working…") : this.question;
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

  /**
   * The hint joins the top layer after the confirm step,
   * because an anchor is usable only when it is earlier in the top layer.
   */
  registerHints = modifier((element: HTMLElement) => {
    if (!supportsAnchors()) return;

    element.style.setProperty("position-anchor", `${this.anchor}-step`);
    element.showPopover();
  });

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
      element.style.setProperty("anchor-name", `${this.anchor}-step`);
      element.showPopover();
    } else {
      element.removeAttribute("popover");
    }

    if (this.trigger) {
      const triggerWidth = this.trigger.getBoundingClientRect().width;

      /**
       * Buttons use the font size of the browser, not of the page.
       * The question uses the same size, so it reads as part of the buttons.
       */
      element.style.setProperty(
        "--inline-confirm-button-font-size",
        getComputedStyle(this.trigger).fontSize,
      );

      element.dataset["side"] = sideThatFits(
        this.trigger.parentElement ?? this.trigger,
        element.getBoundingClientRect().width,
        this.align,
      );
      unfold(element, triggerWidth);
    }

    element.addEventListener("keydown", this.handleKeydown);
    element.addEventListener("focusin", this.stopTimer);
    element.addEventListener("focusout", this.handleFocusOut);
    element.addEventListener("pointerenter", this.handlePointerEnter);
    element.addEventListener("pointerleave", this.handlePointerLeave);
    element.querySelector<HTMLElement>("[data-cancel]")?.focus();

    return () => {
      element.removeEventListener("keydown", this.handleKeydown);
      element.removeEventListener("focusin", this.stopTimer);
      element.removeEventListener("focusout", this.handleFocusOut);
      element.removeEventListener("pointerenter", this.handlePointerEnter);
      element.removeEventListener("pointerleave", this.handlePointerLeave);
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
        {{#let (uniqueId) as |questionId|}}
          <ButtonGroup
            class="nvp__inline-confirm-button__confirm"
            aria-labelledby={{questionId}}
            aria-busy={{if this.isPending "true"}}
            data-pending={{this.isPending}}
            data-side={{this.align}}
            popover="manual"
            {{this.registerGroup}}
          >
            <span
              id={{questionId}}
              class="nvp__inline-confirm-button__question"
              aria-live="polite"
            >{{this.status}}</span>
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
          </ButtonGroup>
          <div
            class="nvp__kbd-hints nvp__inline-confirm-button__kbd-hints surface elevation-lg"
            popover="manual"
            aria-hidden="true"
            {{this.registerHints}}
          >
            press
            <Key>esc</Key>
            to cancel
          </div>
        {{/let}}
      {{/if}}
    </span>
  </template>
}
