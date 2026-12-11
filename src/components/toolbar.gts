import "./variables.css";
import "./focus.css";
import "./button-group.css";
import "./toolbar.css";

import { getTabsterAttribute, MoverDirections } from "tabster";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `role="toolbar"` element.
   *
   * Give it a name with `aria-label` or `aria-labelledby`.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The direction of the toolbar, and so of the arrow keys that move the focus.
     *
     * Defaults to "horizontal": Left and Right Arrow.
     * With "vertical": Up and Down Arrow.
     */
    orientation?: "horizontal" | "vertical";
  };
  Blocks: {
    /**
     * The controls, usually in ButtonGroups.
     *
     * A line shows between two ButtonGroups.
     */
    default: [];
  };
}

/**
 * Tabster (set up by `setupTabster` from ember-primitives) moves the focus:
 * the toolbar is one tab stop, and Tab goes back to the control that had the focus last.
 *
 * Tabster does not wrap from the last control to the first,
 * because APG gives no wrap as the default.
 */
const HORIZONTAL = getTabsterAttribute(
  { mover: { direction: MoverDirections.Horizontal, memorizeCurrent: true } },
  true,
);

const VERTICAL = getTabsterAttribute(
  { mover: { direction: MoverDirections.Vertical, memorizeCurrent: true } },
  true,
);

const isVertical = (orientation: Signature["Args"]["orientation"]) => orientation === "vertical";

export const Toolbar: TOC<Signature> = <template>
  <div
    class="nvp__toolbar"
    role="toolbar"
    aria-orientation={{if (isVertical @orientation) "vertical" "horizontal"}}
    data-tabster={{if (isVertical @orientation) VERTICAL HORIZONTAL}}
    ...attributes
  >
    {{yield}}
  </div>
</template>;
