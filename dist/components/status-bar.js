import "./status-bar.css"
import '../variables-goOgJf2v.js';
import '../focus-C7z7jBjO.js';
import { modifier } from 'ember-modifier';
import { DismissButton } from './-private/dismiss-button.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

/**
 * The bar fades when nothing changes in it for `delay` milliseconds.
 *
 * The content comes from a block, so the args do not show a change.
 * A MutationObserver sees each change, and starts the delay again.
 */
const fadeWhenIdle = modifier((element, [delay, variant]) => {
  element.removeAttribute("data-faded");
  if (delay === undefined || variant === "error") return;
  let timer;
  const restart = () => {
    clearTimeout(timer);
    element.removeAttribute("data-faded");
    timer = setTimeout(() => element.setAttribute("data-faded", ""), delay);
  };
  const observer = new MutationObserver(restart);
  observer.observe(element, {
    childList: true,
    characterData: true,
    subtree: true
  });
  restart();
  return () => {
    observer.disconnect();
    clearTimeout(timer);
  };
});
const isError = variant => variant === "error";
/**
 * A bar with one message: information, progress, success or an error.
 *
 * The caller owns the message.
 * The bar shows it, and tells `@onDismiss` when the user dismisses it.
 */
const StatusBar = setComponentTemplate(precompileTemplate("<div class=\"nvp__status-bar\" data-variant={{if @variant @variant \"info\"}} {{fadeWhenIdle @fadeAfter @variant}} ...attributes>\n  <span class=\"nvp__status-bar__icon\" aria-hidden=\"true\"></span>\n\n  {{!--\n    Both live regions stay on the page, and the message moves between them.\n    A screen reader reads a change in a live region that was already there,\n    but it can miss a live region that comes with its content.\n  --}}\n  <div class=\"nvp__status-bar__message\">\n    <div role=\"status\" class=\"nvp__status-bar__region\">\n      {{#unless (isError @variant)}}\n        {{yield}}\n      {{/unless}}\n    </div>\n    <div role=\"alert\" class=\"nvp__status-bar__region\">\n      {{#if (isError @variant)}}\n        {{yield}}\n      {{/if}}\n    </div>\n  </div>\n\n  {{#if @onDismiss}}\n    <DismissButton class=\"nvp__status-bar__dismiss\" @label={{if @dismissLabel @dismissLabel \"Dismiss\"}} @onClick={{@onDismiss}} />\n  {{/if}}\n</div>", {
  strictMode: true,
  scope: () => ({
    fadeWhenIdle,
    isError,
    DismissButton
  })
}), templateOnly());

export { StatusBar };
//# sourceMappingURL=status-bar.js.map
