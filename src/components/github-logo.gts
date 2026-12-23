import "./logo.css";
import "./-private/sr-only.css";

import GitHubSvg from "./-private/icons/github.svg";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<svg>` element. It is hidden from screen readers.
   *
   * To name the logo, pass `role="img"`, an `aria-label`, and `aria-hidden="false"`.
   */
  Element: SVGSVGElement;
}

/**
 * The GitHub mark, from Octicons. It has the height and the color of the text.
 */
export const GitHubLogo: TOC<Signature> = <template>
  <GitHubSvg
    class="nvp__logo nvp__github-logo"
    fill="currentColor"
    aria-hidden="true"
    ...attributes
  />
</template>;
