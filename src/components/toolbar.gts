import "./variables.css";
import "./focus.css";
import "./-private/sr-only.css";
import "./button-group.css";
import "./toolbar.css";

import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { hash } from "@ember/helper";
import { on } from "@ember/modifier";
import { renderSettled } from "@ember/renderer";
import { buildWaiter } from "@ember/test-waiters";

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
     * With "auto": vertical in a container that is 480px wide or less,
     * but only if the column fits in the height of the parent element.
     * Without a container ancestor (`container-type`), it stays horizontal.
     *
     * While the toolbar shows its labels, it is vertical.
     */
    orientation?: "horizontal" | "vertical" | "auto";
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

/**
 * The menu of a horizontal toolbar is in reverse order, so the toolbar
 * moves the focus with Up, Down, Home, and End itself.
 */
const REVERSED = getTabsterAttribute(
  {
    mover: { direction: MoverDirections.Vertical, memorizeCurrent: true },
    focusable: { ignoreKeydown: { ArrowUp: true, ArrowDown: true, Home: true, End: true } },
  },
  true,
);

const TOGGLE = ".nvp__toolbar__labels-toggle";

/**
 * Down moves the focus to the previous control in the DOM,
 * because the menu shows the last control at the top.
 */
const REVERSED_KEYS: Record<string, (index: number, last: number) => number> = {
  ArrowDown: (index) => Math.max(index - 1, 0),
  ArrowUp: (index, last) => Math.min(index + 1, last),
  Home: (_index, last) => last,
  End: () => 0,
};

function focusInReverse(element: HTMLElement, event: KeyboardEvent) {
  const move = REVERSED_KEYS[event.key];

  if (!move || !(event.target instanceof HTMLElement)) return;

  const controls = Array.from(element.querySelectorAll<HTMLElement>("button, a[href]")).filter(
    (control) => !control.matches(":disabled") && control.checkVisibility(),
  );
  const index = controls.indexOf(event.target);

  if (index === -1) return;

  event.preventDefault();
  controls[move(index, controls.length - 1)]?.focus();
}

/**
 * Gives the toolbar and each icon a view-transition-name,
 * so that each icon moves to its new place on its own.
 * Returns a function that removes the names.
 */
function nameForTransition(element: HTMLElement, name: string) {
  const named: [HTMLElement | SVGElement, string][] = [[element, "nvp-toolbar"]];

  /**
   * The icon is next to the label, but not always a child of the control:
   * Button wraps its content in a span.
   */
  for (const label of labelsOf(element)) {
    for (const sibling of Array.from(label.parentElement?.children ?? [])) {
      if (sibling === label) continue;

      if (sibling instanceof HTMLElement || sibling instanceof SVGElement) {
        named.push([sibling, "nvp-toolbar-icon"]);
      }
    }
  }

  named.forEach(([item, className], index) => {
    item.style.viewTransitionName = `${name}-${index}`;
    item.style.setProperty("view-transition-class", className);
  });

  return () => {
    for (const [item] of named) {
      item.style.viewTransitionName = "";
      item.style.removeProperty("view-transition-class");
    }
  };
}

function labelsOf(element: HTMLElement) {
  return Array.from(element.querySelectorAll<HTMLElement>(".nvp__toolbar__label"));
}

/**
 * A label is named only in the state where it shows.
 * Without an old or a new image, it does not stretch from a zero size:
 * it only fades, at its place in the menu.
 */
/**
 * toolbar.css has a delay for each step up to this one.
 * Later labels share the last step, so a long menu still takes 200ms.
 */
const MAX_STEP = 4;

function nameLabels(element: HTMLElement, name: string, fromBottom = false) {
  const labels = labelsOf(element);

  /**
   * The labels show one after the other, from the fixed corner of the menu.
   */
  const order = labels
    .map((label) => ({ label, top: label.getBoundingClientRect().top }))
    .sort((a, b) => (fromBottom ? b.top - a.top : a.top - b.top))
    .map(({ label }) => label);

  labels.forEach((label, index) => {
    const step = Math.min(order.indexOf(label), MAX_STEP);

    label.style.viewTransitionName = `${name}-label-${index}`;
    label.style.setProperty("view-transition-class", `nvp-toolbar-label nvp-toolbar-step-${step}`);
  });

  return () => {
    for (const label of labels) {
      label.style.viewTransitionName = "";
      label.style.removeProperty("view-transition-class");
    }
  };
}

/**
 * The edges of the toolbar that stay in place, for example the top and the right
 * of a toolbar in the top-right corner of a panel.
 * The box grows from there, and its content does not stretch.
 */
function fixedCorner(before: DOMRect, after: DOMRect) {
  const x =
    Math.abs(after.right - before.right) < Math.abs(after.left - before.left) ? "right" : "left";
  const y =
    Math.abs(after.bottom - before.bottom) < Math.abs(after.top - before.top) ? "bottom" : "top";

  return `nvp-toolbar-${y}-${x}`;
}

const transitions = buildWaiter("nvp.ui:toolbar-labels");

let count = 0;

export class Toolbar extends Component<Signature> {
  @tracked labelsShown = false;
  @tracked autoVertical = false;

  /**
   * A view-transition-name must be unique on the page.
   * The toolbar and its icons add a number to it.
   */
  #transitionName = `nvp-toolbar-${++count}`;
  #element?: HTMLDivElement;
  /**
   * The state at the end of a running view transition.
   */
  #wanted = false;
  #changing = false;

  get isVertical() {
    return this.labelsShown || this.isVerticalWithoutLabels;
  }

  get isVerticalWithoutLabels() {
    if (this.args.orientation === "auto") return this.autoVertical;

    return this.args.orientation === "vertical";
  }

  /**
   * The menu of a horizontal toolbar shows the right end of the row at the top,
   * next to the corner where the menu opens.
   * The menu of a vertical toolbar keeps the order of the column.
   */
  get isReversed() {
    return this.labelsShown && !this.isVerticalWithoutLabels;
  }

  get tabster() {
    if (this.isReversed) return REVERSED;

    return this.isVertical ? VERTICAL : HORIZONTAL;
  }

  toggleLabels = () => this.showLabels(!this.#wanted);

  /**
   * The change from a row of icons to a column of text buttons is large,
   * so a view transition shows where each control goes.
   */
  showLabels(shown: boolean) {
    if (shown === this.#wanted) return;

    this.#wanted = shown;

    /**
     * A new view transition skips the running one: the icons jump to the end,
     * and the page cross-fades. So a fast second click waits for the first change.
     */
    if (this.#changing) return;

    this.#change();
  }

  #change() {
    const shown = this.#wanted;
    const element = this.#element;

    if (
      !element ||
      !document.startViewTransition ||
      matchMedia("(prefers-reduced-motion: reduce)").matches
    ) {
      this.labelsShown = shown;

      return;
    }

    const removeNames = nameForTransition(element, this.#transitionName);
    const before = element.getBoundingClientRect();
    let removeLabelNames = shown ? () => {} : nameLabels(element, this.#transitionName);

    this.#changing = true;

    const token = transitions.beginAsync();
    const transition = document.startViewTransition(async () => {
      this.labelsShown = shown;
      await renderSettled();

      const corner = fixedCorner(before, element.getBoundingClientRect());

      removeLabelNames();

      removeLabelNames = shown
        ? nameLabels(element, this.#transitionName, corner.includes("bottom"))
        : () => {};

      element.style.setProperty("view-transition-class", `nvp-toolbar ${corner}`);
    });

    /**
     * Another view transition on the page can skip this one.
     * The change still happens, without the animation.
     */
    transition.ready.catch(() => {});

    void transition.finished.finally(() => {
      removeNames();
      removeLabelNames();
      this.#changing = false;

      if (this.#wanted !== this.labelsShown) this.#change();

      transitions.endAsync(token);
    });
  }

  rememberElement = modifier((element: HTMLDivElement) => {
    this.#element = element;
  });

  /**
   * The container query only sets `--toolbar-auto`.
   * The toolbar reads it here, so that aria-orientation
   * and the arrow keys always match the layout.
   */
  followContainer = modifier(
    (element: HTMLDivElement, [orientation]: [Signature["Args"]["orientation"]]) => {
      const parent = element.parentElement;

      if (orientation !== "auto" || !parent) return;

      /**
       * 0 until the toolbar was vertical once.
       */
      let columnHeight = 0;

      const update = () => {
        if (this.labelsShown) return;

        if (element.getAttribute("aria-orientation") === "vertical") {
          columnHeight = element.offsetHeight;
        }

        const narrow = getComputedStyle(element).getPropertyValue("--toolbar-auto").trim();
        const fits = columnHeight <= parent.clientHeight;
        const vertical = narrow === "vertical" && fits;

        if (vertical !== this.autoVertical) this.autoVertical = vertical;
      };

      const observer = new ResizeObserver(update);

      observer.observe(parent);
      observer.observe(element);

      return () => observer.disconnect();
    },
  );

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

      this.showLabels(false);
    };

    const onKeydown = (event: KeyboardEvent) => {
      if (this.isReversed) focusInReverse(element, event);
      if (!this.labelsShown || event.key !== "Escape") return;

      this.showLabels(false);
      element.querySelector<HTMLElement>(TOGGLE)?.focus();
    };

    const onOutside = (event: PointerEvent) => {
      if (!this.labelsShown) return;
      if (event.target instanceof Node && element.contains(event.target)) return;

      this.showLabels(false);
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
      data-tabster={{this.tabster}}
      data-reversed={{this.isReversed}}
      data-orientation={{@orientation}}
      data-labels={{this.labelsShown}}
      {{this.rememberElement}}
      {{this.hideLabelsAfterAction}}
      {{this.followContainer @orientation}}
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
