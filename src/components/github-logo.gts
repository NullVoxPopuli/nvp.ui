import "./logo.css";
import "./-private/sr-only.css";

import GitHubSvg from "./-private/icons/github.svg";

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
 * The GitHub mark, from Octicons. It is as tall as the text and has the text color.
 */
export const GitHubLogo: TOC<Signature> = <template>
  <GitHubSvg
    class="nvp__logo nvp__github-logo"
    fill="currentColor"
    aria-hidden="true"
    ...attributes
  />
</template>;
