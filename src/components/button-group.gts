import "./variables.css";
import "./focus.css";
import "./button.css";
import "./button-group.css";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `role="group"` element around the buttons.
   *
   * Give it a name with `aria-label` or `aria-labelledby`,
   * so that screen readers say what the buttons are for.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The direction the buttons are joined in.
     *
     * Defaults to "horizontal".
     */
    orientation?: "horizontal" | "vertical";
  };
  Blocks: {
    /**
     * The buttons to join.
     *
     * Every `<button>` and `<a>` child is a member of the group:
     * Button, ToggleButton, and a Menu trigger.
     */
    default: [];
  };
}

/**
 * Joins Buttons, ToggleButtons and Menu triggers into one shape.
 *
 * The group has no style of its own.
 * Its CSS changes the corners and borders of each child.
 * So a child does not need an argument to know where it is.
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
