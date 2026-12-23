import "./variables.css";
import "./header.css";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  Element: HTMLElement;
  Args: {
    /**
     * Where the header sticks.
     *
     * - `"auto"` (default): to the top, or to the bottom of a narrow or tall container
     * - `"top"`
     * - `"bottom"`
     *
     * `"auto"` needs an ancestor with a `container-type`, such as `<ApplicationShell>`.
     * At the bottom, the parent of the header must be a column flex or grid layout.
     */
    position?: "auto" | "top" | "bottom";
  };
  Blocks: {
    left: [];
    right: [];
  };
}

export const Header: TOC<Signature> = <template>
  <header
    class="nvp__header surface elevation-xl2"
    data-position={{if @position @position "auto"}}
    ...attributes
  >
    <span class="nvp__header__left">
      {{yield to="left"}}
    </span>
    <span class="nvp__header__right">
      {{yield to="right"}}
    </span>
  </header>
</template>;
