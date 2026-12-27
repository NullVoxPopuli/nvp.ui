import "./styles.css"
import '../../variables-C-wD4isD.js';
import '../../focus-B2C8uXTW.js';
import Component from '@glimmer/component';
import CloseSvg from '@material-symbols/svg-600/outlined/close.svg';
import SearchIconSvg from '@material-symbols/svg-600/outlined/search.svg';
import { CommandPalette } from 'ember-primitives/components/command-palette';
import { Icon } from '../-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';

;

function statusOf(items, query) {
  if (items.length === 1) return "1 result";
  if (items.length > 1) return `${items.length} results`;
  if (query.trim()) return `No results for “${query.trim()}”`;
  return "";
}
/**
 * A search field over a list of results, for a command palette or a quick search.
 *
 * It is a styled `CommandPalette` from ember-primitives.
 * The focus stays in the field. The arrow keys move the active result,
 * and Enter picks it.
 *
 * The component renders in place, so it can go in a `Dialog`, a `Window`, a tile
 * of a `TileTree`, or the page.
 *
 * The keyboard handling uses tabster, which the application sets up.
 */
class Search extends Component {
  get label() {
    return this.args.label ?? "Search";
  }
  get placeholder() {
    return this.args.placeholder ?? this.label;
  }
  status = query => this.args.status ?? statusOf(this.args.items, query);
  /**
  * A click with a modifier key on a link opens it in a new tab or window,
  * and the user stays on the search. That is not a pick.
  */
  select = (item, event) => {
    if (item.href && (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey)) return;
    if (item.href && event.button !== 0) return;
    this.args.onSelect?.(item, event);
  };
  /**
  * After a clear, the user types again, so the focus goes back to the field.
  */
  clear = (setQuery, event) => {
    setQuery("");
    const button = event.currentTarget;
    button.closest(".nvp__search__field")?.querySelector("input")?.focus();
  };
  static {
    setComponentTemplate(precompileTemplate("<div class=\"nvp__search\" ...attributes>\n  <CommandPalette @query={{@query}} @onQueryChange={{@onQueryChange}} @hotkey={{@hotkey}} @onOpen={{@onOpen}} as |c|>\n    <div class=\"nvp__search__field\">\n      <Icon @svg={{SearchIconSvg}} class=\"nvp__search__icon\" />\n      {{!-- A dialog focuses its descendant with autofocus when it opens. --}}\n      {{!-- template-lint-disable no-autofocus-attribute --}}\n      <c.Input class=\"nvp__search__input\" aria-label={{this.label}} placeholder={{this.placeholder}} autofocus={{@autofocus}} />\n      {{#if c.query}}\n        <button type=\"button\" class=\"nvp__search__clear\" aria-label=\"Clear the search\" {{on \"click\" (fn this.clear c.setQuery)}}>\n          <Icon @svg={{CloseSvg}} />\n        </button>\n      {{/if}}\n    </div>\n\n    <c.List class=\"nvp__search__results\" data-empty={{if @items.length false true}} as |l|>\n      {{#each @items as |item|}}\n        {{#if item.href}}\n          <l.LinkItem class=\"nvp__search__result\" @href={{item.href}} {{on \"click\" (fn this.select item)}}>\n            {{#if (has-block \"item\")}}\n              {{yield item to=\"item\"}}\n            {{else}}\n              <span class=\"nvp__search__label\">{{item.label}}</span>\n              {{#if item.description}}\n                <span class=\"nvp__search__description\">{{item.description}}</span>\n              {{/if}}\n            {{/if}}\n          </l.LinkItem>\n        {{else}}\n          <l.Item class=\"nvp__search__result\" {{on \"click\" (fn this.select item)}}>\n            {{#if (has-block \"item\")}}\n              {{yield item to=\"item\"}}\n            {{else}}\n              <span class=\"nvp__search__label\">{{item.label}}</span>\n              {{#if item.description}}\n                <span class=\"nvp__search__description\">{{item.description}}</span>\n              {{/if}}\n            {{/if}}\n          </l.Item>\n        {{/if}}\n      {{/each}}\n    </c.List>\n\n    <p class=\"nvp__search__status\" role=\"status\">{{this.status c.query}}</p>\n  </CommandPalette>\n</div>", {
      strictMode: true,
      scope: () => ({
        CommandPalette,
        Icon,
        SearchIconSvg,
        CloseSvg
      })
    }), this);
  }
}

export { Search };
//# sourceMappingURL=component.js.map
