import "./variables.css";
import "./navigation.css";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<nav>` element. If the page has more than one, give each an `aria-label`.
   */
  // there is no HTMLNavigationElement — <nav> is a plain HTMLElement
  Element: HTMLElement;
  Blocks: {
    /**
     * Usually one or more `<NavigationList>`s.
     */
    default: [];
  };
}

/**
 * A sticky `<nav>` that scrolls when it is taller than the viewport.
 *
 * `--navigation-top` is the space above it. `<ApplicationShell>` sets it to the height of its header.
 *
 * @example
 * ```gts
 * import { Navigation } from "nvp.ui/navigation";
 * import { NavigationList } from "nvp.ui/navigation-list";
 *
 * <template>
 *   <Navigation aria-label="Documentation">
 *     <NavigationList @label="Get started">
 *       <li><a href="/intro" aria-current="page">Intro</a></li>
 *     </NavigationList>
 *   </Navigation>
 * </template>
 * ```
 */
export const Navigation: TOC<Signature> = <template>
  <nav class="nvp__navigation" ...attributes>
    {{yield}}
  </nav>
</template>;
