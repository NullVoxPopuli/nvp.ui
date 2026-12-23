import "./variables.css";
import "./focus.css";
import "./status-bar.css";

import { modifier } from "ember-modifier";

import { DismissButton } from "./-private/dismiss-button.gts";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The bar.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The kind of message. Default: `"info"`.
     *
     * Screen readers announce an `"error"` immediately, and the others when the user is idle.
     */
    variant?: "info" | "progress" | "success" | "error";

    /**
     * Adds a dismiss button. Called when the user clicks it.
     *
     * The bar does not hide itself, so remove the message here.
     */
    onDismiss?: () => void;

    /**
     * The accessible name of the dismiss button. Default: `"Dismiss"`.
     */
    dismissLabel?: string;

    /**
     * Fades the bar out this many milliseconds after its content changes.
     * New content shows it again.
     *
     * An `"error"` does not fade.
     */
    fadeAfter?: number;
  };
  Blocks: {
    /**
     * The message.
     */
    default: [];
  };
}

/**
 * The bar fades when nothing changes in it for `delay` milliseconds.
 *
 * The content comes from a block, so the args do not show a change.
 * A MutationObserver sees each change, and starts the delay again.
 */
const fadeWhenIdle = modifier(
  (element: HTMLElement, [delay, variant]: [number | undefined, string | undefined]) => {
    element.removeAttribute("data-faded");

    if (delay === undefined || variant === "error") return;

    let timer: ReturnType<typeof setTimeout> | undefined;

    const restart = () => {
      clearTimeout(timer);
      element.removeAttribute("data-faded");
      timer = setTimeout(() => element.setAttribute("data-faded", ""), delay);
    };

    const observer = new MutationObserver(restart);

    observer.observe(element, { childList: true, characterData: true, subtree: true });
    restart();

    return () => {
      observer.disconnect();
      clearTimeout(timer);
    };
  },
);

const isError = (variant: Signature["Args"]["variant"]) => variant === "error";

/**
 * Shows one message: information, progress, success, or an error.
 * It stays until you change it.
 */
export const StatusBar: TOC<Signature> = <template>
  <div
    class="nvp__status-bar"
    data-variant={{if @variant @variant "info"}}
    {{fadeWhenIdle @fadeAfter @variant}}
    ...attributes
  >
    <span class="nvp__status-bar__icon" aria-hidden="true"></span>

    {{!
      Both live regions stay on the page, and the message moves between them.
      A screen reader reads a change in a live region that was already there,
      but it can miss a live region that comes with its content.
    }}
    <div class="nvp__status-bar__message">
      <div role="status" class="nvp__status-bar__region">
        {{#unless (isError @variant)}}
          {{yield}}
        {{/unless}}
      </div>
      <div role="alert" class="nvp__status-bar__region">
        {{#if (isError @variant)}}
          {{yield}}
        {{/if}}
      </div>
    </div>

    {{#if @onDismiss}}
      <DismissButton
        class="nvp__status-bar__dismiss"
        @label={{if @dismissLabel @dismissLabel "Dismiss"}}
        @onClick={{@onDismiss}}
      />
    {{/if}}
  </div>
</template>;
