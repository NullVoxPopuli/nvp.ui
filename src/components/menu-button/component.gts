import "../variables.css";
import "./styles.css";

import { uniqueId } from "@ember/helper";

import ArrowDropDownSvg from "@material-symbols/svg-600/outlined/arrow_drop_down.svg";
import CheckSvg from "@material-symbols/svg-600/outlined/check.svg";

import { Icon } from "../-private/icon.gts";
import { Button } from "../button.gts";
import { ButtonGroup } from "../button-group.gts";
import { Menu } from "../menu.gts";
import { currentAction } from "./current-action.ts";

import type { Signature as ButtonSignature } from "../button.gts";
import type { MenuItems } from "../menu.gts";
import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

/**
 * An action in a `MenuButton`.
 */
export interface MenuButtonAction {
  /**
   * A stable id, for example to store the selection in the URL.
   */
  id: string;

  /**
   * The name of the action in the menu, for example "Squash and merge".
   */
  title: string;

  /**
   * The text of the main button when this action is selected. Default: the `title`.
   */
  label?: string;

  /**
   * A short sentence under the title.
   */
  description?: string;

  /**
   * Shows the action in the menu, but prevents selecting it.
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
     * The actions, in menu order.
     * For custom markup, omit this and use the `<:default>` and `<:menu>` blocks.
     */
    actions?: MenuButtonAction[];

    /**
     * The `id` of the selected action. Default: the first action that is not disabled.
     */
    selected?: string;

    /**
     * Called when the user selects an action in the menu. This does not run the action.
     *
     * Pass the new `id` back as `@selected`.
     */
    onSelect?: (action: MenuButtonAction) => void;

    /**
     * Called when the user clicks the main button. Run the selected action here.
     */
    onClick?: (event: Event) => void;

    /**
     * The accessible name of the group, for example "Merge".
     */
    label: string;

    /**
     * The accessible name of the caret button and of the menu,
     * for example "Choose merge method".
     */
    menuLabel: string;

    /**
     * The color of both buttons.
     */
    variant?: ButtonSignature["Args"]["variant"];

    /**
     * The reason both buttons are disabled.
     * The main button stays focusable and shows it, as on `Button`.
     */
    disabled?: ButtonSignature["Args"]["disabled"];
  };
  Blocks: {
    /**
     * The content of the main button.
     * Default: the `label` or `title` of the selected action.
     */
    default: [];

    /**
     * The menu items, in place of `@actions`.
     * Yields the items of `Menu`, plus `Choice`.
     */
    menu: [MenuButtonItems];
  };
}

export interface ChoiceSignature {
  Element: HTMLButtonElement;
  Args: {
    /**
     * Whether the item is selected.
     */
    checked: boolean;

    /**
     * A short sentence under the title.
     */
    description?: string;

    /**
     * Prevents selecting the item. A click on it does not close the menu.
     */
    disabled?: boolean;

    /**
     * Called when the user selects the item.
     */
    onSelect?: () => void;
  };
  Blocks: {
    /**
     * The title, which is also the accessible name.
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
      <Icon @svg={{CheckSvg}} class="nvp__menu-button__check" />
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
          <Icon @svg={{ArrowDropDownSvg}} class="nvp__menu-button__caret" />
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
