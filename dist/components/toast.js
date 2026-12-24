import "./toast.css"
import '../variables-C-wD4isD.js';
import '../focus-B2C8uXTW.js';
import { renderSettled } from '@ember/renderer';
import { buildWaiter } from '@ember/test-waiters';
import CheckCircleSvg from '@material-symbols/svg-600/outlined/check_circle-fill.svg';
import InfoSvg from '@material-symbols/svg-600/outlined/info-fill.svg';
import { modifier } from 'ember-modifier';
import { DismissButton } from './-private/dismiss-button.js';
import { Icon } from './-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const DEFAULT_DURATION = 5000;
/**
 * The region joins the top layer once, when it renders,
 * so a toast in it shows above the rest of the page.
 */
const showPopover = modifier(element => {
  element.showPopover();
});
/**
 * Calls `onTimeout` after `duration` milliseconds.
 *
 * The time is a CSS animation, which toast.css pauses
 * while the pointer is on the toast or the focus is in it.
 */
const autoDismiss = modifier((element, [duration, onTimeout]) => {
  if (!Number.isFinite(duration)) return;
  const end = event => {
    if (event.target === element && event.animationName === "nvp__toast__time") onTimeout();
  };
  element.style.setProperty("--toast-duration", `${duration}ms`);
  element.setAttribute("data-timed", "");
  element.addEventListener("animationend", end);
  return () => {
    element.style.removeProperty("--toast-duration");
    element.removeAttribute("data-timed");
    element.removeEventListener("animationend", end);
  };
});
/**
 * Toasts with the same variant and message become one stack,
 * so that a repeated message takes the space of one toast.
 * The stack shows at the place of its newest toast, which is in front.
 *
 * CSS cannot compare text, so this sets the properties for the CSS
 * each time a toast or a message changes.
 */
const stackToasts = modifier(list => {
  const update = () => {
    const stacks = new Map();
    for (const toast of list.querySelectorAll(":scope > .nvp__toast")) {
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
    attributeFilter: ["data-variant"]
  });
  update();
  return () => observer.disconnect();
});
const durationOf = duration => duration ?? DEFAULT_DURATION;
/**
 * For each list of toasts, the element that had the focus before the focus went into the list.
 */
const focusBefore = new WeakMap();
/**
 * The focus that moves after a dismiss comes from the page, not from outside the list,
 * so it keeps the element from before.
 */
let refocusingAfterDismiss = false;
const rememberFocusBefore = modifier(list => {
  const handler = event => {
    const from = event.relatedTarget;
    if (refocusingAfterDismiss) return;
    if (from instanceof HTMLElement && list.contains(from)) return;
    if (from instanceof HTMLElement) {
      focusBefore.set(list, from);
    } else {
      focusBefore.delete(list);
    }
  };
  list.addEventListener("focusin", handler);
  return () => list.removeEventListener("focusin", handler);
});
/**
 * Tests wait for the focus to move after a dismiss.
 */
const refocusing = buildWaiter("nvp.ui:toast-refocus");
const rowOf = toast => Number(toast.style.getPropertyValue("--toast-row"));
/**
 * The caller removes the toast, and the focus in it would fall to the page.
 * After the render, the focus goes to the dismiss button of the next toast,
 * or else of the toast before, or else back to where it was before the toaster.
 * A dismiss with the focus outside the toast leaves the focus alone.
 */
function dismissByUser(onDismiss, event) {
  const toast = event?.currentTarget?.closest(".nvp__toast");
  const list = toast?.parentElement;
  if (!toast || !list || !toast.contains(document.activeElement)) {
    onDismiss();
    return;
  }
  const row = rowOf(toast);
  const token = refocusing.beginAsync();
  onDismiss();
  void renderSettled().then(() => {
    const active = document.activeElement;
    if (toast.isConnected || active && active !== document.body) return;
    const fronts = Array.from(list.querySelectorAll(":scope > .nvp__toast:not([inert])")).sort((a, b) => rowOf(a) - rowOf(b));
    const next = fronts.find(front => rowOf(front) >= row) ?? fronts.at(-1);
    const target = next?.querySelector(".nvp__toast__dismiss") ?? focusBefore.get(list);
    if (!target?.isConnected) return;
    refocusingAfterDismiss = true;
    target.focus();
    refocusingAfterDismiss = false;
  }).finally(() => refocusing.endAsync(token));
}
/**
 * Escape anywhere in the toast dismisses it.
 * The key comes from the dismiss button, the only focusable part,
 * or from content in the block.
 */
const dismissOnEscape = modifier((element, [onDismiss]) => {
  const handler = event => {
    if (event.key === "Escape") dismissByUser(onDismiss, event);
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
const Toaster = setComponentTemplate(precompileTemplate("<section class=\"nvp__toaster\" popover=\"manual\" aria-label={{if @label @label \"Notifications\"}} data-position={{if @position @position \"bottom-end\"}} {{showPopover}} ...attributes>\n  <ol class=\"nvp__toaster__list\" aria-live=\"polite\" {{stackToasts}} {{rememberFocusBefore}}>\n    {{yield}}\n  </ol>\n</section>", {
  strictMode: true,
  scope: () => ({
    showPopover,
    stackToasts,
    rememberFocusBefore
  })
}), templateOnly());
/**
 * A short message that goes away by itself.
 * Use it for news that the user can miss, for example "Saved".
 *
 * For an error, use a `<StatusBar>`: an error stays until the user reads it.
 */
const Toast = setComponentTemplate(precompileTemplate("<li class=\"nvp__toast\" data-variant={{if @variant @variant \"info\"}} {{autoDismiss (durationOf @duration) (fn @onDismiss \"timeout\")}} {{dismissOnEscape (fn @onDismiss \"dismiss\")}} ...attributes>\n  {{#if (eq @variant \"success\")}}\n    <Icon @svg={{CheckCircleSvg}} class=\"nvp__toast__icon\" />\n  {{else}}\n    <Icon @svg={{InfoSvg}} class=\"nvp__toast__icon\" />\n  {{/if}}\n\n  <div class=\"nvp__toast__message\">{{yield}}</div>\n\n  <DismissButton class=\"nvp__toast__dismiss\" @label={{if @dismissLabel @dismissLabel \"Dismiss\"}} @onClick={{fn dismissByUser (fn @onDismiss \"dismiss\")}} />\n</li>", {
  strictMode: true,
  scope: () => ({
    autoDismiss,
    durationOf,
    dismissOnEscape,
    Icon,
    CheckCircleSvg,
    InfoSvg,
    DismissButton,
    dismissByUser
  })
}), templateOnly());

export { Toast, Toaster };
//# sourceMappingURL=toast.js.map
