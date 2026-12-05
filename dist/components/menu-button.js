import "./menu-button.css"
import '../variables-goOgJf2v.js';
import { uniqueId } from '@ember/helper';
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
const Caret = setComponentTemplate(precompileTemplate("<svg class=\"nvp__menu-button__caret\" aria-hidden=\"true\" viewBox=\"0 0 16 16\" width=\"1em\" height=\"1em\" fill=\"currentColor\"><path d=\"m4.427 7.427 3.396 3.396a.25.25 0 0 0 .354 0l3.396-3.396A.25.25 0 0 0 11.396 7H4.604a.25.25 0 0 0-.177.427Z\" /></svg>", {
  strictMode: true
}), templateOnly());
const Check = setComponentTemplate(precompileTemplate("<svg class=\"nvp__menu-button__check\" aria-hidden=\"true\" viewBox=\"0 0 16 16\" width=\"1em\" height=\"1em\" fill=\"currentColor\"><path d=\"M13.78 4.22a.75.75 0 0 1 0 1.06l-7.25 7.25a.75.75 0 0 1-1.06 0L2.22 9.28a.751.751 0 0 1 .018-1.042.751.751 0 0 1 1.042-.018L6 10.94l6.72-6.72a.75.75 0 0 1 1.06 0Z\" /></svg>", {
  strictMode: true
}), templateOnly());
const Choice = setComponentTemplate(precompileTemplate("{{#let (uniqueId) (uniqueId) as |titleId descriptionId|}}\n  {{!-- The menu role is on <menu.Content>, which the linter cannot see.\n      The check icon is aria-hidden, so the item has no semantic children. --}}\n  {{!-- template-lint-disable require-context-role require-presentational-children --}}\n  <@Item class=\"nvp__menu-button__item\" role=\"menuitemradio\" aria-checked={{ariaChecked @checked}} aria-disabled={{if @disabled \"true\"}} aria-labelledby={{titleId}} aria-describedby={{if @description descriptionId}} @onSelect={{fn choose @disabled @onSelect}} ...attributes>\n    <Check />\n    <span id={{titleId}} class=\"nvp__menu-button__title\">{{yield}}</span>\n    {{#if @description}}\n      <span id={{descriptionId}} class=\"nvp__menu-button__description\">\n        {{@description}}\n      </span>\n    {{/if}}\n  </@Item>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    uniqueId,
    ariaChecked,
    choose,
    Check
  })
}), templateOnly());
const MenuButton = setComponentTemplate(precompileTemplate("{{#let (currentAction @actions @selected) as |current|}}\n  <ButtonGroup aria-label={{@label}} class=\"nvp__menu-button\" data-variant={{@variant}} ...attributes>\n    <Button class=\"nvp__menu-button__action\" @variant={{@variant}} @disabled={{@disabled}} @onClick={{@onClick}}>\n      {{#if (has-block)}}\n        {{yield}}\n      {{else}}\n        {{labelOf current}}\n      {{/if}}\n    </Button>\n\n    <Menu @placement=\"bottom-end\" as |menu|>\n      {{!-- The native disabled attribute keeps the menu from opening.\n          The main button already explains why the control is disabled. --}}\n      <Button class=\"nvp__menu-button__toggle\" @variant={{@variant}} aria-label={{@menuLabel}} aria-disabled={{if @disabled \"true\"}} disabled={{if @disabled true}} {{menu.trigger}}>\n        <Caret />\n      </Button>\n\n      <menu.Content class=\"nvp__menu-button__menu\" as |Items|>\n        {{#let (hash Item=Items.Item LinkItem=Items.LinkItem Separator=Items.Separator Choice=(component Choice Item=Items.Item)) as |items|}}\n          {{#if (has-block \"menu\")}}\n            {{yield items to=\"menu\"}}\n          {{else}}\n            {{#each @actions as |choice|}}\n              <items.Choice @checked={{isCurrent choice current}} @description={{choice.description}} @disabled={{choice.disabled}} @onSelect={{fn select choice @onSelect}}>{{choice.title}}</items.Choice>\n            {{/each}}\n          {{/if}}\n        {{/let}}\n      </menu.Content>\n    </Menu>\n  </ButtonGroup>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    currentAction,
    ButtonGroup,
    Button,
    labelOf,
    Menu,
    Caret,
    Choice,
    isCurrent,
    select
  })
}), templateOnly());

export { MenuButton };
//# sourceMappingURL=menu-button.js.map
