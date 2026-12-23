import "./variables.css";
import "./focus.css";
import "./navigation-list.css";

import { uniqueId } from "@ember/helper";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<ul>` element. Its children are your own `<li>`s, with any kind of link.
   *
   * Set `aria-current="page"` on the link to the current page.
   * Links with an `active` class get the same style.
   */
  Element: HTMLUListElement;
  Args: {
    /**
     * A label above the list, and its accessible name. It is not a heading element.
     */
    label?: string;
  };
  Blocks: {
    /**
     * The `<li>`s, each with a link.
     */
    default: [];
  };
}

/**
 * A list of links, with an optional label. Wrap it in `<Navigation>` or a `<nav>`.
 *
 * @example
 * ```gts
 * import { NavigationList } from "nvp.ui/navigation-list";
 *
 * <template>
 *   <NavigationList @label="Get started">
 *     <li><a href="/intro" aria-current="page">Intro</a></li>
 *     <li><a href="/install">Installation</a></li>
 *   </NavigationList>
 * </template>
 * ```
 */
export const NavigationList: TOC<Signature> = <template>
  {{#let (uniqueId) as |labelId|}}
    {{#if @label}}
      <span class="nvp__navigation-list__label" id={{labelId}}>{{@label}}</span>
    {{/if}}
    <ul class="nvp__navigation-list" aria-labelledby={{if @label labelId}} ...attributes>
      {{yield}}
    </ul>
  {{/let}}
</template>;
