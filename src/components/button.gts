import "./variables.css";
import "./focus.css";
import "./button.css";

import { fn, uniqueId } from "@ember/helper";
import { on } from "@ember/modifier";

import { modifier } from "ember-modifier";
import { Popover } from "ember-primitives/components/popover";

import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

export interface Signature {
  /**
   * The underlying `<button>` element.
   *
   * Attributes and modifiers are forwarded via `...attributes`,
   * enabling toggle-button state (`aria-pressed`), extra event
   * listeners, test selectors, etc.
   */
  Element: HTMLButtonElement;
  Args: {
    /**
     * The `@disabled` describes why a button is disabled.
     * This information will appear in a focusable tooltip so that users may
     * understand why their button is disabled.
     *
     * Additionally, when clicking the button, the `@disabled` information will appear.
     *
     * Sets the `aria-disabled` attribute as well.
     *
     * The reason takes the place of the `@tooltip`, which does not render while the button is disabled.
     */
    disabled?: string | ComponentLike;

    /**
     * A short hint that shows on hover and on keyboard focus,
     * for example what an icon-only button does and its shortcut key.
     *
     * Screen readers get it as the description of the button.
     * Escape hides it until the pointer or the focus leaves.
     *
     * If `@disabled` is set, the `@disabled` reason takes the place of the tooltip:
     * the `@tooltip` does not render, for sighted users or for screen readers.
     */
    tooltip?: string | ComponentLike;

    /**
     * What action to perform upon click
     */
    onClick?: (event: Event) => void;

    /**
     * What colors to make the button.
     *
     * `bare` removes the button chrome entirely (background, border,
     * shadow) so the button aligns flush with surrounding content.
     */
    variant?: "danger" | "primary" | "secondary" | "default" | "bare" | undefined;

    /**
     * Content before the button contents (such as for an icon)
     *
     * The `<:start>` block should not be used if using this arg
     */
    start?: string;
    /**
     * Content after the button contents (such as for an icon)
     *
     * The `<:end>` block should not be used if using this arg
     */
    end?: string;
  };
  Blocks: {
    /**
     * Default content for button contents
     */
    default: [];
    /**
     * Default content for button contents
     */
    text: [];
    /**
     * Content before the button contents (such as for an icon)
     *
     * The `@start` arg should not be used if using this block
     */
    start: [];
    /**
     * Content after the button contents (such as for an icon)
     *
     * The `@end` arg should not be used if using this block
     */
    end: [];
  };
}

const or = (a: unknown, b: unknown) => a || b;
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
