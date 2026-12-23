import "./variables.css";
import "./focus.css";
import "./button.css";

import { uniqueId } from "@ember/helper";

import { modifier } from "ember-modifier";
import { Popover } from "ember-primitives/components/popover";

import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

export interface Signature {
  /**
   * The `<button>` element.
   */
  Element: HTMLButtonElement;
  Args: {
    /**
     * The reason the button is disabled. Setting it disables the button.
     *
     * The button gets `aria-disabled`, so it stays focusable, and shows the reason in a tooltip.
     * The reason replaces `@tooltip`.
     */
    disabled?: string | ComponentLike;

    /**
     * A hint that appears on hover and keyboard focus.
     *
     * It is the accessible description of the button, not its name,
     * so an icon-only button still needs an `aria-label`.
     */
    tooltip?: string | ComponentLike;

    /**
     * Called when the user clicks the button.
     */
    onClick?: (event: Event) => void;

    /**
     * The color of the button. `bare` removes the background, border, and shadow.
     */
    variant?: "danger" | "primary" | "secondary" | "default" | "bare" | undefined;

    /**
     * Text or an emoji before the content. For an icon, use the `<:start>` block, not both.
     */
    start?: string;
    /**
     * Text or an emoji after the content. For an icon, use the `<:end>` block, not both.
     */
    end?: string;
  };
  Blocks: {
    /**
     * The content of the button.
     */
    default: [];
    /**
     * The content of the button, for use with the other named blocks.
     */
    text: [];
    /**
     * Content before the text, such as an icon. Replaces `@start`.
     */
    start: [];
    /**
     * Content after the text, such as an icon. Replaces `@end`.
     */
    end: [];
  };
}

const isString = (x: unknown) => typeof x === "string";

function handleClick(
  disabled: Signature["Args"]["disabled"],
  onClick: Signature["Args"]["onClick"],
  event: Event,
) {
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
const hints = modifier((element: HTMLElement) => {
  const reshow = () => {
    for (const popover of element.querySelectorAll<HTMLElement>("[popover]")) {
      if (!popover.matches(":popover-open")) popover.showPopover();
    }
  };
  const dismiss = (event: KeyboardEvent) => {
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

const tooltipFor = (
  disabled: Signature["Args"]["disabled"],
  tooltip: Signature["Args"]["tooltip"],
  id: string,
) => (!disabled && tooltip ? id : undefined);

export const Button: TOC<Signature> = <template>
  <Popover as |popover|>
    {{#let (uniqueId) as |tooltipId|}}
      <button
        class="nvp__button"
        data-variant={{@variant}}
        aria-disabled={{Boolean @disabled}}
        aria-describedby={{tooltipFor @disabled @tooltip tooltipId}}
        type="button"
        ...attributes
        {{popover.reference}}
        {{hints}}
        {{on "click" (fn handleClick @disabled @onClick)}}
      >
        {{#if (or (has-block "start") @start)}}
          <span>{{@start}}{{yield to="start"}}</span>
        {{/if}}

        {{#if (or (has-block) (has-block "text"))}}
          <span class="nvp__button__text">{{yield}}{{yield to="text"}}</span>
        {{/if}}

        {{#if (or (has-block "end") @end)}}
          <span>{{@end}}{{yield to="end"}}</span>
        {{/if}}

        {{! This block must come after the main button content
          so that screen readers read the button context and then
          the disabled reason in that order.

          It would be confusing to read the reason before you know what the reason is for.
      }}
        {{#if @disabled}}
          {{! Needs more work -- maybe using a menu instead of popover }}
          {{! template-lint-disable no-nested-interactive }}
          <popover.Content tabindex="0" class="nvp__button__disabled-reason">
            {{#if (isString @disabled)}}
              {{@disabled}}
            {{else}}
              <@disabled />
            {{/if}}
            <div class="arrow" {{popover.arrow}}></div>
          </popover.Content>
        {{else if @tooltip}}
          {{! Hidden from the name of the button. aria-describedby still reads it. }}
          <popover.Content
            id={{tooltipId}}
            role="tooltip"
            aria-hidden="true"
            class="nvp__button__tooltip"
          >
            {{#if (isString @tooltip)}}
              {{@tooltip}}
            {{else}}
              <@tooltip />
            {{/if}}
            <div class="arrow" {{popover.arrow}}></div>
          </popover.Content>
        {{/if}}
      </button>
    {{/let}}

  </Popover>
</template>;
