import "../variables.css";
import "../focus.css";
import "../-private/sr-only.css";
import "../button-group.css";
import "./styles.css";
import Component from "@glimmer/component";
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
export declare const ToolbarLabel: TOC<ToolbarLabelSignature>;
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
export declare const LabelsToggle: TOC<LabelsToggleSignature>;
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
            }
        ];
    };
}
export declare class Toolbar extends Component<Signature> {
    #private;
    labelsShown: boolean;
    autoVertical: boolean;
    get isVertical(): boolean;
    get isVerticalWithoutLabels(): boolean;
    /**
     * The menu of a horizontal toolbar shows the right end of the row at the top,
     * next to the corner where the menu opens.
     * The menu of a vertical toolbar keeps the order of the column.
     */
    get isReversed(): boolean;
    get tabster(): string;
    toggleLabels: () => void;
    showLabels(shown: boolean): void;
    /**
     * A modifier runs after the render changed the layout, and before the next frame.
     */
    animate: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: [boolean];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLDivElement;
    }>;
    /**
     * The container query only sets `--toolbar-auto`.
     * The toolbar reads it here, so that aria-orientation
     * and the arrow keys always match the layout.
     */
    followContainer: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: ["auto" | "horizontal" | "vertical" | undefined];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLDivElement;
    }>;
    /**
     * The labels are a help for the next action, not a mode:
     * an action, Escape, or a tap outside of the toolbar hides them.
     */
    hideLabelsAfterAction: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: unknown[];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLDivElement;
    }>;
}
//# sourceMappingURL=component.d.ts.map