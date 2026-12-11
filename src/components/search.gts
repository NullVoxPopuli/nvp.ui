import "./variables.css";
import "./focus.css";
import "./search.css";

import Component from "@glimmer/component";

import CloseSvg from "@material-symbols/svg-600/outlined/close.svg";
import SearchIconSvg from "@material-symbols/svg-600/outlined/search.svg";
import { CommandPalette } from "ember-primitives/components/command-palette";

import { Icon } from "./-private/icon.gts";

import type { SearchItem } from "./-private/search-item.ts";

export interface SearchSignature<T extends SearchItem = SearchItem> {
  /**
   * The element around the field, the results and the status line.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The results to show, in the order to show them.
     *
     * The component does not filter. Read the text in `@onQueryChange`,
     * and give back the items that match it.
     */
    items: T[];

    /**
     * Called with the text in the field each time it changes.
     */
    onQueryChange?: (query: string) => void;

    /**
     * The text in the field. When this value changes, the field shows it.
     *
     * The component keeps its own copy too,
     * so this value does not need to follow each key press.
     */
    query?: string;

    /**
     * Called when the user picks a result,
     * with a click, or with Enter in the field.
     *
     * Enter with no active result picks the first result.
     */
    onSelect?: (item: T, event: Event) => void;

    /**
     * The accessible name of the field. Default: `"Search"`.
     */
    label?: string;

    /**
     * The hint in the empty field. Default: the `@label`.
     */
    placeholder?: string;

    /**
     * Puts the focus in the field when a `Dialog` or a `Window` around it opens.
     *
     * Use it only in a dialog or a window.
     * On the page, it moves the focus when the page loads, with no warning to the user.
     */
    autofocus?: boolean;

    /**
     * The text in the status line under the results.
     * A screen reader reads it when it changes.
     *
     * Default: the number of results, or "No results" when the field has text and nothing matches.
     */
    status?: string;

    /**
     * A key combination that calls `@onOpen` from anywhere on the page, such as `"mod+k"`.
     * `mod` is Meta on macOS and Control on other systems.
     *
     * The key combination works only while the component is on the page.
     */
    hotkey?: string;

    /**
     * Called when the user presses the `@hotkey`.
     * For example, the `open` of the `Dialog` that the search is in.
     */
    onOpen?: () => void;
  };
  Blocks: {
    /**
     * Replaces the label and the description of each result.
     */
    item: [item: T];
  };
}

function statusOf(items: SearchItem[], query: string) {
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
 * of a `WindowContainer`, or the page.
 *
 * The keyboard handling uses tabster, which the application sets up.
 */
export class Search<T extends SearchItem = SearchItem> extends Component<SearchSignature<T>> {
  get label() {
    return this.args.label ?? "Search";
  }

  get placeholder() {
    return this.args.placeholder ?? this.label;
  }

  status = (query: string) => this.args.status ?? statusOf(this.args.items, query);

  /**
   * A click with a modifier key on a link opens it in a new tab or window,
   * and the user stays on the search. That is not a pick.
   */
  select = (item: T, event: MouseEvent) => {
    if (item.href && (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey)) return;
    if (item.href && event.button !== 0) return;

    this.args.onSelect?.(item, event);
  };

  /**
   * After a clear, the user types again, so the focus goes back to the field.
   */
  clear = (setQuery: (query: string) => void, event: MouseEvent) => {
    setQuery("");

    const button = event.currentTarget as HTMLElement;

    button.closest(".nvp__search__field")?.querySelector("input")?.focus();
  };

  <template>
    <div class="nvp__search" ...attributes>
      <CommandPalette
        @query={{@query}}
        @onQueryChange={{@onQueryChange}}
        @hotkey={{@hotkey}}
        @onOpen={{@onOpen}}
        as |c|
      >
        <div class="nvp__search__field">
          <Icon @svg={{SearchIconSvg}} class="nvp__search__icon" />
          {{! A dialog focuses its descendant with autofocus when it opens. }}
          {{! template-lint-disable no-autofocus-attribute }}
          <c.Input
            class="nvp__search__input"
            aria-label={{this.label}}
            placeholder={{this.placeholder}}
            autofocus={{@autofocus}}
          />
          {{#if c.query}}
            <button
              type="button"
              class="nvp__search__clear"
              aria-label="Clear the search"
              {{on "click" (fn this.clear c.setQuery)}}
            >
              <Icon @svg={{CloseSvg}} />
            </button>
          {{/if}}
        </div>

        <c.List class="nvp__search__results" data-empty={{if @items.length false true}} as |l|>
          {{#each @items as |item|}}
            {{#if item.href}}
              <l.LinkItem
                class="nvp__search__result"
                @href={{item.href}}
                {{on "click" (fn this.select item)}}
              >
                {{#if (has-block "item")}}
                  {{yield item to="item"}}
                {{else}}
                  <span class="nvp__search__label">{{item.label}}</span>
                  {{#if item.description}}
                    <span class="nvp__search__description">{{item.description}}</span>
                  {{/if}}
                {{/if}}
              </l.LinkItem>
            {{else}}
              <l.Item class="nvp__search__result" {{on "click" (fn this.select item)}}>
                {{#if (has-block "item")}}
                  {{yield item to="item"}}
                {{else}}
                  <span class="nvp__search__label">{{item.label}}</span>
                  {{#if item.description}}
                    <span class="nvp__search__description">{{item.description}}</span>
                  {{/if}}
                {{/if}}
              </l.Item>
            {{/if}}
          {{/each}}
        </c.List>

        <p class="nvp__search__status" role="status">{{this.status c.query}}</p>
      </CommandPalette>
    </div>
  </template>
}
