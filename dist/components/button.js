import '../variables-goOgJf2v.js';
import '../focus-C7z7jBjO.js';
import '../button-BPgeLyPB.js';
import { uniqueId } from '@ember/helper';
import { modifier } from 'ember-modifier';
import { Popover } from 'ember-primitives/components/popover';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

const isString = x => typeof x === "string";
function handleClick(disabled, onClick, event) {
  if (disabled) return;
  onClick?.(event);
}
/**
 * Escape hides the tooltip, and so does nothing else,
 * as WCAG 1.4.13 asks for content on hover or focus.
 *
 * A popover that is open before an element goes full screen
 * is closed by the browser, so hover and focus open it again.
 */
const hints = modifier(element => {
  const reshow = () => {
    for (const popover of element.querySelectorAll("[popover]")) {
      if (!popover.matches(":popover-open")) popover.showPopover();
    }
  };
  const dismiss = event => {
    if (event.key === "Escape") element.setAttribute("data-hints-dismissed", "");
  };
  const reset = () => element.removeAttribute("data-hints-dismissed");
  element.addEventListener("pointerenter", reshow);
  element.addEventListener("focusin", reshow);
  element.addEventListener("keydown", dismiss);
  element.addEventListener("pointerleave", reset);
  element.addEventListener("focusout", reset);
  return () => {
    element.removeEventListener("pointerenter", reshow);
    element.removeEventListener("focusin", reshow);
    element.removeEventListener("keydown", dismiss);
    element.removeEventListener("pointerleave", reset);
    element.removeEventListener("focusout", reset);
  };
});
const tooltipFor = (disabled, tooltip, id) => !disabled && tooltip ? id : undefined;
const Button = setComponentTemplate(precompileTemplate("<Popover as |popover|>\n  {{#let (uniqueId) as |tooltipId|}}\n    <button class=\"nvp__button\" data-variant={{@variant}} aria-disabled={{Boolean @disabled}} aria-describedby={{tooltipFor @disabled @tooltip tooltipId}} type=\"button\" ...attributes {{popover.reference}} {{hints}} {{on \"click\" (fn handleClick @disabled @onClick)}}>\n      {{#if (or (has-block \"start\") @start)}}\n        <span>{{@start}}{{yield to=\"start\"}}</span>\n      {{/if}}\n\n      {{#if (or (has-block) (has-block \"text\"))}}\n        <span class=\"nvp__button__text\">{{yield}}{{yield to=\"text\"}}</span>\n      {{/if}}\n\n      {{#if (or (has-block \"end\") @end)}}\n        <span>{{@end}}{{yield to=\"end\"}}</span>\n      {{/if}}\n\n      {{!-- This block must come after the main button content\n        so that screen readers read the button context and then\n        the disabled reason in that order.\n\n        It would be confusing to read the reason before you know what the reason is for.\n    --}}\n      {{#if @disabled}}\n        {{!-- Needs more work -- maybe using a menu instead of popover --}}\n        {{!-- template-lint-disable no-nested-interactive --}}\n        <popover.Content tabindex=\"0\" class=\"nvp__button__disabled-reason\">\n          {{#if (isString @disabled)}}\n            {{@disabled}}\n          {{else}}\n            <@disabled />\n          {{/if}}\n          <div class=\"arrow\" {{popover.arrow}}></div>\n        </popover.Content>\n      {{else if @tooltip}}\n        {{!-- Hidden from the name of the button. aria-describedby still reads it. --}}\n        <popover.Content id={{tooltipId}} role=\"tooltip\" aria-hidden=\"true\" class=\"nvp__button__tooltip\">\n          {{#if (isString @tooltip)}}\n            {{@tooltip}}\n          {{else}}\n            <@tooltip />\n          {{/if}}\n          <div class=\"arrow\" {{popover.arrow}}></div>\n        </popover.Content>\n      {{/if}}\n    </button>\n  {{/let}}\n\n</Popover>", {
  strictMode: true,
  scope: () => ({
    Popover,
    uniqueId,
    Boolean,
    tooltipFor,
    hints,
    handleClick,
    isString
  })
}), templateOnly());

export { Button };
//# sourceMappingURL=button.js.map
