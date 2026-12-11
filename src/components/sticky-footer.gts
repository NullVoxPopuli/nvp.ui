import "./variables.css";
import "./sticky-footer.css";

import { StickyFooter as PrimitiveStickyFooter } from "ember-primitives/layout/sticky-footer";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The wrapper around the content and the footer.
   */
  Element: HTMLDivElement;
  Blocks: {
    /**
     * The page, for example a `<main>` element.
     */
    content: [];
    /**
     * The start of the footer, for example who made the site.
     */
    left: [];
    /**
     * The end of the footer, for example links.
     */
    right: [];
  };
}

/**
 * A footer at the bottom of the window when the content is short,
 * and after the content when the content is long.
 *
 * The page scrolls, not an element inside it,
 * so that a phone can hide its browser bars on scroll.
 */
export const StickyFooter: TOC<Signature> = <template>
  <PrimitiveStickyFooter class="nvp__sticky-footer" ...attributes>
    <:content>{{yield to="content"}}</:content>
    <:footer>
      <footer class="nvp__sticky-footer__bar">
        <div class="nvp__sticky-footer__inner">
          <div class="nvp__sticky-footer__left">{{yield to="left"}}</div>
          <div class="nvp__sticky-footer__right">{{yield to="right"}}</div>
        </div>
      </footer>
    </:footer>
  </PrimitiveStickyFooter>
</template>;
