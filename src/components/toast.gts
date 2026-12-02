import "./variables.css";
import "./focus.css";
import "./toast.css";

import { fn } from "@ember/helper";

import { modifier } from "ember-modifier";

import { DismissButton } from "./-private/dismiss-button.gts";

import type { TOC } from "@ember/component/template-only";

export interface ToasterSignature {
  /**
   * The region that holds the toasts.
   * It is in the top layer, so no parent clips it.
   */
  Element: HTMLElement;
  Args: {
    /**
     * The name of the region for screen readers.
     * Default: `"Notifications"`.
     */
    label?: string;

    /**
     * The corner of the window for the toasts.
     * Default: `"bottom-end"`.
     */
    position?: "top-start" | "top-end" | "bottom-start" | "bottom-end";
  };
  Blocks: {
    /**
     * The `<Toast>` components.
     */
    default: [];
  };
}

export type DismissReason = "timeout" | "dismiss";

export interface ToastSignature {
  /**
   * One toast, an item in the list of the `<Toaster>`.
   */
  Element: HTMLLIElement;
  Args: {
    /**
     * Called when the toast must go away.
     * The caller removes the toast.
     *
     * The reason is `"timeout"` when the time is over,
     * and `"dismiss"` when the user clicks the dismiss button or presses Escape.
     */
    onDismiss: (reason: DismissReason) => void;

    /**
     * How many milliseconds the toast shows. Default: `5000`.
     *
     * The time stops while the pointer is on the toast,
     * or while the focus is in it.
     * `Infinity` keeps the toast until the user dismisses it.
     */
    duration?: number;

    /**
     * The color of the toast. Default: `"info"`.
     */
    variant?: "info" | "success";

    /**
     * The name of the dismiss button for screen readers.
     * Default: `"Dismiss"`.
     */
    dismissLabel?: string;
  };
  Blocks: {
    /**
     * The message.
     */
    default: [];
  };
}

const DEFAULT_DURATION = 5000;

/**
 * The region joins the top layer once, when it renders,
 * so a toast in it shows above the rest of the page.
 */
const showPopover = modifier((element: HTMLElement) => {
  element.showPopover();
});

/**
 * Calls `onTimeout` after `duration` milliseconds.
 *
 * The pointer on the toast, or the focus in it, stops the time,
 * so that the user can read the message and reach the button.
 * When both leave, the time continues from where it stopped.
 */
const autoDismiss = modifier(
  (element: HTMLElement, [duration, onTimeout]: [number, () => void]) => {
    if (!Number.isFinite(duration)) return;

    let remaining = duration;
    let startedAt = 0;
    let timer: ReturnType<typeof setTimeout> | undefined;
    let hovered = false;
    let focused = false;

    const run = () => {
      if (timer !== undefined || hovered || focused) return;

      element.removeAttribute("data-paused");
      startedAt = performance.now();
      timer = setTimeout(onTimeout, remaining);
    };

    const stop = () => {
      element.setAttribute("data-paused", "");

      if (timer === undefined) return;

      clearTimeout(timer);
      timer = undefined;
      remaining -= performance.now() - startedAt;
    };

    const enter = () => {
      hovered = true;
      stop();
    };
    const leave = () => {
      hovered = false;
      run();
    };
    const focusIn = () => {
      focused = true;
      stop();
    };
    const focusOut = (event: FocusEvent) => {
      if (element.contains(event.relatedTarget as Node | null)) return;

      focused = false;
      run();
    };

    element.addEventListener("pointerenter", enter);
    element.addEventListener("pointerleave", leave);
    element.addEventListener("focusin", focusIn);
    element.addEventListener("focusout", focusOut);
    run();

    return () => {
      clearTimeout(timer);
      element.removeEventListener("pointerenter", enter);
      element.removeEventListener("pointerleave", leave);
      element.removeEventListener("focusin", focusIn);
      element.removeEventListener("focusout", focusOut);
    };
  },
);

/**
 * Toasts with the same variant and message become one stack,
 * so that a repeated message takes the space of one toast.
 * The stack shows at the place of its newest toast, which is in front.
 *
 * CSS cannot compare text, so this sets the properties for the CSS
 * each time a toast or a message changes.
 */
const stackToasts = modifier((list: HTMLElement) => {
  const update = () => {
    const stacks = new Map<string, HTMLElement[]>();

    for (const toast of list.querySelectorAll<HTMLElement>(":scope > .nvp__toast")) {
      const message = toast.querySelector(".nvp__toast__message")?.textContent?.trim();
      const key = `${toast.dataset["variant"]}\n${message}`;
      const stack = stacks.get(key);

      /**
       * A stack moves to the place of its newest toast.
       */
      if (stack) {
        stacks.delete(key);
        stack.push(toast);
        stacks.set(key, stack);
      } else {
        stacks.set(key, [toast]);
      }
    }

    let row = 0;

    for (const stack of stacks.values()) {
      row++;

      stack.forEach((toast, index) => {
        const depth = stack.length - 1 - index;

        toast.style.setProperty("--toast-row", String(row));
        toast.style.setProperty("--toast-depth", String(depth));
        toast.style.setProperty("--toast-stack-size", String(stack.length));

        /**
         * Only the toast in front takes the pointer and the focus.
         */
        toast.inert = depth > 0;
        toast.toggleAttribute("data-stacked", depth > 0);

        if (depth === 0 && stack.length > 1) {
          toast.setAttribute("data-stack-count", String(stack.length));
        } else {
          toast.removeAttribute("data-stack-count");
        }
      });
    }
  };

  const observer = new MutationObserver(update);

  observer.observe(list, {
    childList: true,
    subtree: true,
    characterData: true,
    attributeFilter: ["data-variant"],
  });
  update();

  return () => observer.disconnect();
});

const durationOf = (duration: number | undefined) => duration ?? DEFAULT_DURATION;

/**
 * Escape anywhere in the toast dismisses it.
 * The key comes from the dismiss button, the only focusable part,
 * or from content in the block.
 */
const dismissOnEscape = modifier((element: HTMLElement, [onDismiss]: [() => void]) => {
  const handler = (event: KeyboardEvent) => {
    if (event.key === "Escape") onDismiss();
  };

  element.addEventListener("keydown", handler);

  return () => element.removeEventListener("keydown", handler);
});

/**
 * The place on the page for toasts.
 * Render it once, for example in the application template,
 * and put each `<Toast>` in it.
 *
 * The list is a polite live region:
 * a screen reader reads each new toast when the user is idle.
 *
 * Toasts with the same variant and message show as one stack,
 * with a count on the toast in front.
 */
export const Toaster: TOC<ToasterSignature> = <template>
  <section
    class="nvp__toaster"
    popover="manual"
    aria-label={{if @label @label "Notifications"}}
    data-position={{if @position @position "bottom-end"}}
    {{showPopover}}
    ...attributes
  >
    <ol class="nvp__toaster__list" aria-live="polite" {{stackToasts}}>
      {{yield}}
    </ol>
  </section>
</template>;

/**
 * A short message that goes away by itself.
 * Use it for news that the user can miss, for example "Saved".
 *
 * For an error, use a `<StatusBar>`: an error stays until the user reads it.
 */
export const Toast: TOC<ToastSignature> = <template>
  <li
    class="nvp__toast"
    data-variant={{if @variant @variant "info"}}
    {{autoDismiss (durationOf @duration) (fn @onDismiss "timeout")}}
    {{dismissOnEscape (fn @onDismiss "dismiss")}}
    ...attributes
  >
    <div class="nvp__toast__message">{{yield}}</div>

    <DismissButton
      class="nvp__toast__dismiss"
      @label={{if @dismissLabel @dismissLabel "Dismiss"}}
      @onClick={{fn @onDismiss "dismiss"}}
    />
  </li>
</template>;
