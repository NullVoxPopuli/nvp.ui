import "./variables.css";
import "./sticky-footer.css";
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
export declare const StickyFooter: TOC<Signature>;
//# sourceMappingURL=sticky-footer.d.ts.map