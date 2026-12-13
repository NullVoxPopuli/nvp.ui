import "./variables.css";
import "./focus.css";
import "./-private/sr-only.css";
import "./button-group.css";
import "./toolbar.css";

import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { hash } from "@ember/helper";
import { on } from "@ember/modifier";

import HelpSvg from "@material-symbols/svg-600/outlined/help.svg";
import { modifier } from "ember-modifier";
import { getTabsterAttribute, MoverDirections } from "tabster";

import { Icon } from "./-private/icon.gts";

import type { TOC } from "@ember/component/template-only";
import type { WithBoundArgs } from "@glint/template";

export interface ToolbarLabelSignature {
  Element: HTMLSpanElement;
  Blocks: {
    /**
     * The text of the control.
     */
    default: [];
  };
}

/**
 * The text of a control that shows only an icon.
 *
 * Screen readers read it as the name of the control.
 * On the screen, it shows only while the toolbar shows its labels.
 *
 * The toolbar yields it as `Label`. A component that renders a control
 * in a toolbar can import it instead.
 */
export const ToolbarLabel: TOC<ToolbarLabelSignature> = <template>
  <span class="nvp__toolbar__label" ...attributes>{{yield}}</span>
</template>;

export interface LabelsToggleSignature {
  /**
   * The `<button>` that shows and hides the labels.
   */
  Element: HTMLButtonElement;
  Args: {
    /**
     * When the button shows.
     *
     * Defaults to "touch": only on devices with a touch screen,
     * because there `title` and hover tooltips do not show.
     * With "always": on every device.
     */
    showOn?: "touch" | "always";
    /**
     * Whether the labels show. The toolbar gives it.
     */
    pressed: boolean;
    /**
     * Shows or hides the labels. The toolbar gives it.
     */
    onClick: () => void;
  };
  Blocks: {
    /**
     * The content of the button. Defaults to a help icon.
     */
    default?: [];
  };
}

/**
 * The toolbar yields it as `LabelsToggle`.
 */
export const LabelsToggle: TOC<LabelsToggleSignature> = <template>
  <button
    type="button"
    class="nvp__toolbar__labels-toggle"
    data-show-on={{if @showOn @showOn "touch"}}
    aria-pressed={{if @pressed "true" "false"}}
    title="Show labels"
    {{on "click" @onClick}}
    ...attributes
  >
    {{#if (has-block)}}
      {{yield}}
    {{else}}
      <Icon @svg={{HelpSvg}} />
    {{/if}}
    <ToolbarLabel>Show labels</ToolbarLabel>
  </button>
</template>;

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
     *
     * While the toolbar shows its labels, it is vertical.
     */
    orientation?: "horizontal" | "vertical";
  };
  Blocks: {
    /**
     * The controls, usually in ButtonGroups.
     *
     * A line shows between two ButtonGroups.
     */
    default: [
      {
        /**
         * The text of a control that shows only an icon.
         * Put it in the control, next to the icon.
         */
        Label: typeof ToolbarLabel;
        /**
         * A button that changes the icons into text buttons
         * until the next action.
         */
        LabelsToggle: WithBoundArgs<typeof LabelsToggle, "pressed" | "onClick">;
      },
    ];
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

const TOGGLE = ".nvp__toolbar__labels-toggle";

export class Toolbar extends Component<Signature> {
  @tracked labelsShown = false;

  get isVertical() {
    return this.labelsShown || this.args.orientation === "vertical";
  }

  toggleLabels = () => (this.labelsShown = !this.labelsShown);

  /**
   * The labels are a help for the next action, not a mode:
   * an action, Escape, or a tap outside of the toolbar hides them.
   */
  hideLabelsAfterAction = modifier((element: HTMLDivElement) => {
    const onClick = (event: MouseEvent) => {
      if (!this.labelsShown) return;
      if (!(event.target instanceof Element)) return;
      if (event.target.closest(TOGGLE)) return;
      if (!event.target.closest("button, a")) return;

      this.labelsShown = false;
    };

    const onKeydown = (event: KeyboardEvent) => {
      if (!this.labelsShown || event.key !== "Escape") return;

      this.labelsShown = false;
      element.querySelector<HTMLElement>(TOGGLE)?.focus();
    };

    const onOutside = (event: PointerEvent) => {
      if (!this.labelsShown) return;
      if (event.target instanceof Node && element.contains(event.target)) return;

      this.labelsShown = false;
    };

    element.addEventListener("click", onClick);
    element.addEventListener("keydown", onKeydown);
    document.addEventListener("pointerdown", onOutside, true);

    return () => {
      element.removeEventListener("click", onClick);
      element.removeEventListener("keydown", onKeydown);
      document.removeEventListener("pointerdown", onOutside, true);
    };
  });

  <template>
    <div
      class="nvp__toolbar"
      role="toolbar"
      aria-orientation={{if this.isVertical "vertical" "horizontal"}}
      data-tabster={{if this.isVertical VERTICAL HORIZONTAL}}
      data-labels={{this.labelsShown}}
      {{this.hideLabelsAfterAction}}
      ...attributes
    >
      {{yield
        (hash
          Label=ToolbarLabel
          LabelsToggle=(component LabelsToggle pressed=this.labelsShown onClick=this.toggleLabels)
        )
      }}
    </div>
  </template>
}
