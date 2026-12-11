import "./logo.css";

import EmberSvg from "./-private/icons/ember.svg";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<svg>` element.
   * The logo is hidden from screen readers, so the link or the text next to it gives the name.
   * To give the logo its own name, pass `role="img"` and an `aria-label`, and `aria-hidden="false"`.
   */
  Element: SVGSVGElement;
}

/**
 * The one-color Ember wordmark. It is as tall as the text and has the text color.
 */
export const EmberLogo: TOC<Signature> = <template>
  <EmberSvg
    class="nvp__logo nvp__ember-logo"
    fill="currentColor"
    aria-hidden="true"
    ...attributes
  />
</template>;
