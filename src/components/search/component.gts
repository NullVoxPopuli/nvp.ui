import "../variables.css";
import "../focus.css";
import "./styles.css";

import Component from "@glimmer/component";

import CloseSvg from "@material-symbols/svg-600/outlined/close.svg";
import SearchIconSvg from "@material-symbols/svg-600/outlined/search.svg";
import { CommandPalette } from "ember-primitives/components/command-palette";

import { Icon } from "../-private/icon.gts";

import type { SearchItem } from "./item.ts";

export interface SearchSignature<T extends SearchItem = SearchItem> {
  /**
   * The element around the field, the results, and the status line.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The results, in order. The component does not filter them.
     */
    items: T[];

    /**
     * Called with the text in the field when it changes. Update `@items` here.
     */
    onQueryChange?: (query: string) => void;

    /**
     * Sets the text in the field when the value changes.
     * The component keeps its own copy, so you do not need to update this on each key press.
     */
    query?: string;

    /**
     * Called when the user picks a result, with a click or Enter.
     */
    onSelect?: (item: T, event: Event) => void;

    /**
     * The accessible name of the field. Default: `"Search"`.
     */
    label?: string;

    /**
     * The placeholder of the field. Default: the `@label`.
     */
    placeholder?: string;

    /**
     * Focuses the field when the `Dialog` or `FloatingWindow` around it opens.
     *
     * Do not use it outside of these, because it moves focus when the page loads.
     */
    autofocus?: boolean;

    /**
     * The status line under the results, which screen readers announce.
     * Default: the number of results, or "No results".
     */
    status?: string;

    /**
     * A page-wide shortcut that calls `@onOpen`, such as `"mod+k"`.
     * `mod` is Meta on macOS, and Control elsewhere.
     *
     * It works only while the component is rendered.
     */
    hotkey?: string;

    /**
     * Called when the user presses the `@hotkey`, for example to open the `Dialog` around the search.
     */
    onOpen?: () => void;
  };
  Blocks: {
    /**
     * Replaces the label and description of each result.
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
 * A search field with a list of results, for example for a command palette.
 * It renders in place, so it can go in a `Dialog`, a `FloatingWindow`, or a `Tile`.
 *
 * The arrow keys need tabster, which the app sets up.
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
