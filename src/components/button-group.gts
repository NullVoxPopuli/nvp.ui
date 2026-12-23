import "./variables.css";
import "./focus.css";
import "./button.css";
import "./button-group.css";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `role="group"` element. Name it with `aria-label` or `aria-labelledby`.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The direction the buttons are joined in. Default: `"horizontal"`.
     */
    orientation?: "horizontal" | "vertical";
  };
  Blocks: {
    /**
     * The buttons to join. Direct `<button>` and `<a>` children join the group,
     * such as a `Button`, a `ToggleButton`, or a `Menu` trigger.
     */
    default: [];
  };
}

/**
 * Joins buttons into one shape, with shared borders.
 */
export const ButtonGroup: TOC<Signature> = <template>
  <div
    class="nvp__button-group"
    role="group"
    data-orientation={{if @orientation @orientation "horizontal"}}
    ...attributes
  >
    {{yield}}
  </div>
</template>;
