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
     * The page content, for example a `<main>` element.
     */
    content: [];
    /**
     * The start of the footer.
     */
    left: [];
    /**
     * The end of the footer.
     */
    right: [];
  };
}

/**
 * A page layout with a footer.
 * The footer is at the bottom of the window, or after the content when it is long.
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
