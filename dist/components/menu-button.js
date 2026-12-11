import "./menu-button.css"
import '../variables-goOgJf2v.js';
import { uniqueId } from '@ember/helper';
import ArrowDropDownSvg from '@material-symbols/svg-600/outlined/arrow_drop_down.svg';
import CheckSvg from '@material-symbols/svg-600/outlined/check.svg';
import { Icon } from './-private/icon.js';
import { currentAction } from './-private/menu-button.js';
import { Button } from './button.js';
import { ButtonGroup } from './button-group.js';
import { Menu } from './menu.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

const labelOf = action => action?.label ?? action?.title;
const isCurrent = (action, current) => action.id === current?.id;
const ariaChecked = checked => checked ? "true" : "false";
function select(action, onSelect) {
  onSelect?.(action);
}
function choose(disabled, onSelect, event) {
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
const Choice = setComponentTemplate(precompileTemplate("{{#let (uniqueId) (uniqueId) as |titleId descriptionId|}}\n  {{!-- The menu role is on <menu.Content>, which the linter cannot see.\n      The check icon is aria-hidden, so the item has no semantic children. --}}\n  {{!-- template-lint-disable require-context-role require-presentational-children --}}\n  <@Item class=\"nvp__menu-button__item\" role=\"menuitemradio\" aria-checked={{ariaChecked @checked}} aria-disabled={{if @disabled \"true\"}} aria-labelledby={{titleId}} aria-describedby={{if @description descriptionId}} @onSelect={{fn choose @disabled @onSelect}} ...attributes>\n    <Icon @svg={{CheckSvg}} class=\"nvp__menu-button__check\" />\n    <span id={{titleId}} class=\"nvp__menu-button__title\">{{yield}}</span>\n    {{#if @description}}\n      <span id={{descriptionId}} class=\"nvp__menu-button__description\">\n        {{@description}}\n      </span>\n    {{/if}}\n  </@Item>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    uniqueId,
    ariaChecked,
    choose,
    Icon,
    CheckSvg
  })
}), templateOnly());
const MenuButton = setComponentTemplate(precompileTemplate("{{#let (currentAction @actions @selected) as |current|}}\n  <ButtonGroup aria-label={{@label}} class=\"nvp__menu-button\" data-variant={{@variant}} ...attributes>\n    <Button class=\"nvp__menu-button__action\" @variant={{@variant}} @disabled={{@disabled}} @onClick={{@onClick}}>\n      {{#if (has-block)}}\n        {{yield}}\n      {{else}}\n        {{labelOf current}}\n      {{/if}}\n    </Button>\n\n    <Menu @placement=\"bottom-end\" as |menu|>\n      {{!-- The native disabled attribute keeps the menu from opening.\n          The main button already explains why the control is disabled. --}}\n      <Button class=\"nvp__menu-button__toggle\" @variant={{@variant}} aria-label={{@menuLabel}} aria-disabled={{if @disabled \"true\"}} disabled={{if @disabled true}} {{menu.trigger}}>\n        <Icon @svg={{ArrowDropDownSvg}} class=\"nvp__menu-button__caret\" />\n      </Button>\n\n      <menu.Content class=\"nvp__menu-button__menu\" as |Items|>\n        {{#let (hash Item=Items.Item LinkItem=Items.LinkItem Separator=Items.Separator Choice=(component Choice Item=Items.Item)) as |items|}}\n          {{#if (has-block \"menu\")}}\n            {{yield items to=\"menu\"}}\n          {{else}}\n            {{#each @actions as |choice|}}\n              <items.Choice @checked={{isCurrent choice current}} @description={{choice.description}} @disabled={{choice.disabled}} @onSelect={{fn select choice @onSelect}}>{{choice.title}}</items.Choice>\n            {{/each}}\n          {{/if}}\n        {{/let}}\n      </menu.Content>\n    </Menu>\n  </ButtonGroup>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    currentAction,
    ButtonGroup,
    Button,
    labelOf,
    Menu,
    Icon,
    ArrowDropDownSvg,
    Choice,
    isCurrent,
    select
  })
}), templateOnly());

export { MenuButton };
//# sourceMappingURL=menu-button.js.map
