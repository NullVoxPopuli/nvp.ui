import "./variables.css";
import "./menu-button.css";

import { fn, uniqueId } from "@ember/helper";

import { currentAction } from "./-private/menu-button.ts";
import { Button } from "./button.gts";
import { ButtonGroup } from "./button-group.gts";
import { Menu } from "./menu.gts";

import type { Signature as ButtonSignature } from "./button.gts";
import type { TOC } from "@ember/component/template-only";

/**
 * One action that a MenuButton can run.
 */
export interface MenuButtonAction {
  /**
   * Stable key for the action.
   *
   * The caller keeps it as the selected action,
   * for example in the URL or in local storage.
   */
  id: string;

  /**
   * Name of the action in the menu, for example "Squash and merge".
   */
  title: string;

  /**
   * Text of the main button while this action is the current one.
   *
   * Defaults to the `title`.
   */
  label?: string;

  /**
   * One short sentence under the title in the menu.
   */
  description?: string;

  /**
   * Shows the action in the menu, but it cannot become the current action.
   */
  disabled?: boolean;
}

export interface Signature {
  /**
   * The `role="group"` element around the two buttons.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * All actions, in menu order.
     */
    actions: MenuButtonAction[];

    /**
     * The `id` of the current action, which the main button runs.
     *
     * The caller owns this value, so it can live in the URL or in local storage.
     * An unknown or missing id falls back to the first action.
     */
    selected?: string;

    /**
     * Called when the user picks an action in the menu.
     *
     * Picking an action does not run it.
     * Pass the new `id` back in as `@selected` to change the main button.
     */
    onSelect?: (action: MenuButtonAction) => void;

    /**
     * Called when the user clicks the main button,
     * with the current action.
     */
    onClick?: (action: MenuButtonAction, event: Event) => void;

    /**
     * Accessible name of the group, for example "Merge".
     */
    label: string;

    /**
     * Accessible name of the button that opens the menu,
     * for example "Choose merge method".
     *
     * The menu gets the same name.
     */
    menuLabel: string;

    /**
     * What colors to make the two buttons.
     */
    variant?: ButtonSignature["Args"]["variant"];

    /**
     * The `@disabled` describes why the whole control is disabled.
     *
     * The main button stays focusable and shows the reason, like `<Button>`.
     * The caret button cannot be focused or opened.
     */
    disabled?: ButtonSignature["Args"]["disabled"];
  };
}

const labelOf = (action: MenuButtonAction | undefined) => action?.label ?? action?.title;

const checked = (action: MenuButtonAction, current: MenuButtonAction | undefined) =>
  action.id === current?.id ? "true" : "false";

function run(
  action: MenuButtonAction | undefined,
  onClick: Signature["Args"]["onClick"],
  event: Event,
) {
  if (!action) return;

  onClick?.(action, event);
}

function pick(action: MenuButtonAction, onSelect: Signature["Args"]["onSelect"], event: Event) {
  /**
   * The menu closes on a click listener that comes after this one.
   * A disabled item keeps the menu open, as the APG asks.
   */
  if (action.disabled) {
    event.stopImmediatePropagation();

    return;
  }

  onSelect?.(action);
}

const Caret = <template>
  <svg
    class="nvp__menu-button__caret"
    aria-hidden="true"
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="currentColor"
  ><path
      d="m4.427 7.427 3.396 3.396a.25.25 0 0 0 .354 0l3.396-3.396A.25.25 0 0 0 11.396 7H4.604a.25.25 0 0 0-.177.427Z"
    /></svg>
</template>;

const Check = <template>
  <svg
    class="nvp__menu-button__check"
    aria-hidden="true"
    viewBox="0 0 16 16"
    width="1em"
    height="1em"
    fill="currentColor"
  ><path
      d="M13.78 4.22a.75.75 0 0 1 0 1.06l-7.25 7.25a.75.75 0 0 1-1.06 0L2.22 9.28a.751.751 0 0 1 .018-1.042.751.751 0 0 1 1.042-.018L6 10.94l6.72-6.72a.75.75 0 0 1 1.06 0Z"
    /></svg>
</template>;

export const MenuButton: TOC<Signature> = <template>
  {{#let (currentAction @actions @selected) as |current|}}
    <ButtonGroup
      aria-label={{@label}}
      class="nvp__menu-button"
      data-variant={{@variant}}
      ...attributes
    >
      <Button
        class="nvp__menu-button__action"
        @variant={{@variant}}
        @disabled={{@disabled}}
        @onClick={{fn run current @onClick}}
      >
        {{labelOf current}}
      </Button>

      <Menu @placement="bottom-end" as |menu|>
        {{! The native disabled attribute keeps the menu from opening.
            The main button already explains why the control is disabled. }}
        <Button
          class="nvp__menu-button__toggle"
          @variant={{@variant}}
          aria-label={{@menuLabel}}
          aria-disabled={{if @disabled "true"}}
          disabled={{if @disabled true}}
          {{menu.trigger}}
        >
          <Caret />
        </Button>

        <menu.Content class="nvp__menu-button__menu" as |Items|>
          {{#each @actions as |choice|}}
            {{#let (uniqueId) (uniqueId) as |titleId descriptionId|}}
              {{! The menu role is on <menu.Content>, which the linter cannot see.
                  The check icon is aria-hidden, so the item has no semantic children. }}
              {{! template-lint-disable require-context-role require-presentational-children }}
              <Items.Item
                class="nvp__menu-button__item"
                role="menuitemradio"
                aria-checked={{checked choice current}}
                aria-disabled={{if choice.disabled "true"}}
                aria-labelledby={{titleId}}
                aria-describedby={{if choice.description descriptionId}}
                @onSelect={{fn pick choice @onSelect}}
              >
                <Check />
                <span id={{titleId}} class="nvp__menu-button__title">{{choice.title}}</span>
                {{#if choice.description}}
                  <span id={{descriptionId}} class="nvp__menu-button__description">
                    {{choice.description}}
                  </span>
                {{/if}}
              </Items.Item>
            {{/let}}
          {{/each}}
        </menu.Content>
      </Menu>
    </ButtonGroup>
  {{/let}}
</template>;
