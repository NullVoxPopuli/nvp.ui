import "./variables.css";
import "./menu-button.css";

import { fn, hash, uniqueId } from "@ember/helper";

import { currentAction } from "./-private/menu-button.ts";
import { Button } from "./button.gts";
import { ButtonGroup } from "./button-group.gts";
import { Menu } from "./menu.gts";

import type { Signature as ButtonSignature } from "./button.gts";
import type { MenuItems } from "./menu.gts";
import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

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
     *
     * The short form: MenuButton renders the main button text
     * and one menu item per action.
     * Leave it out and use the `default` and `menu` blocks for full control.
     */
    actions?: MenuButtonAction[];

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
     * Called when the user clicks the main button.
     *
     * The caller owns the current action (`@selected`),
     * so it already knows which action to run.
     */
    onClick?: (event: Event) => void;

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
  Blocks: {
    /**
     * The content of the main button.
     *
     * Defaults to the `label` or `title` of the current action.
     */
    default: [];

    /**
     * The menu items, in place of the items made from `@actions`.
     *
     * The same items as `<Menu>`, plus `Choice`:
     * an item with a check mark, a title and a description.
     */
    menu: [MenuButtonItems];
  };
}

export interface ChoiceSignature {
  Element: HTMLButtonElement;
  Args: {
    /**
     * Shows the check mark, and sets `aria-checked`.
     */
    checked: boolean;

    /**
     * One short sentence under the title.
     */
    description?: string;

    /**
     * Keeps the item in the menu, but a click on it does nothing,
     * and the menu stays open.
     */
    disabled?: boolean;

    /**
     * Called when the user picks the item.
     */
    onSelect?: () => void;
  };
  Blocks: {
    /**
     * The title of the item, which is also its accessible name.
     */
    default: [];
  };
}

export interface MenuButtonItems extends MenuItems {
  Choice: ComponentLike<ChoiceSignature>;
}

const labelOf = (action: MenuButtonAction | undefined) => action?.label ?? action?.title;

const isCurrent = (action: MenuButtonAction, current: MenuButtonAction | undefined) =>
  action.id === current?.id;

const ariaChecked = (checked: boolean) => (checked ? "true" : "false");

function select(action: MenuButtonAction, onSelect: Signature["Args"]["onSelect"]) {
  onSelect?.(action);
}

function choose(disabled: boolean | undefined, onSelect: (() => void) | undefined, event: Event) {
  /**
   * The menu closes on a click listener that comes after this one.
   * A disabled item keeps the menu open, as the APG asks.
   */
  if (disabled) {
    event.stopImmediatePropagation();

    return;
  }

  onSelect?.();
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

const Choice: TOC<ChoiceSignature & { Args: { Item: MenuItems["Item"] } }> = <template>
  {{#let (uniqueId) (uniqueId) as |titleId descriptionId|}}
    {{! The menu role is on <menu.Content>, which the linter cannot see.
        The check icon is aria-hidden, so the item has no semantic children. }}
    {{! template-lint-disable require-context-role require-presentational-children }}
    <@Item
      class="nvp__menu-button__item"
      role="menuitemradio"
      aria-checked={{ariaChecked @checked}}
      aria-disabled={{if @disabled "true"}}
      aria-labelledby={{titleId}}
      aria-describedby={{if @description descriptionId}}
      @onSelect={{fn choose @disabled @onSelect}}
      ...attributes
    >
      <Check />
      <span id={{titleId}} class="nvp__menu-button__title">{{yield}}</span>
      {{#if @description}}
        <span id={{descriptionId}} class="nvp__menu-button__description">
          {{@description}}
        </span>
      {{/if}}
    </@Item>
  {{/let}}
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
        @onClick={{@onClick}}
      >
        {{#if (has-block)}}
          {{yield}}
        {{else}}
          {{labelOf current}}
        {{/if}}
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
          {{#let
            (hash
              Item=Items.Item
              LinkItem=Items.LinkItem
              Separator=Items.Separator
              Choice=(component Choice Item=Items.Item)
            )
            as |items|
          }}
            {{#if (has-block "menu")}}
              {{yield items to="menu"}}
            {{else}}
              {{#each @actions as |choice|}}
                <items.Choice
                  @checked={{isCurrent choice current}}
                  @description={{choice.description}}
                  @disabled={{choice.disabled}}
                  @onSelect={{fn select choice @onSelect}}
                >{{choice.title}}</items.Choice>
              {{/each}}
            {{/if}}
          {{/let}}
        </menu.Content>
      </Menu>
    </ButtonGroup>
  {{/let}}
</template>;
