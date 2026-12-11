import "./logo.css";
import "./-private/sr-only.css";

import { emberLogoFill } from "./-private/ember-logo-color.ts";
import EmberSvg from "./-private/icons/ember.svg";

import type { EmberLogoColor } from "./-private/ember-logo-color.ts";
import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<svg>` element.
   * The logo is hidden from screen readers, so the link or the text next to it gives the name.
   * To give the logo its own name, pass `role="img"` and an `aria-label`, and `aria-hidden="false"`.
   */
  Element: SVGSVGElement;
  Args: {
    /**
     * One of the colors that the Ember brand guidelines allow. The default is `"red"`.
     *
     * Use red on a black or white background.
     * On other backgrounds, use black or white, whichever has more contrast.
     * On an Ember red background, use only white.
     */
    color?: EmberLogoColor;
  };
}

/**
 * The Ember wordmark. It is as tall as the text.
 * The fill is set after the caller attributes, so the logo always has a color from the Ember brand guidelines.
 */
export const EmberLogo: TOC<Signature> = <template>
  <EmberSvg
    class="nvp__logo nvp__ember-logo"
    aria-hidden="true"
    ...attributes
    fill={{emberLogoFill @color}}
  />
</template>;
