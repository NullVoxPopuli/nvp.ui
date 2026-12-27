import "./variables.css";
import "./focus.css";
import "./button.css";
import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";
export interface Signature {
    /**
     * The underlying `<button>` element.
     *
     * Attributes and modifiers are forwarded via `...attributes`,
     * enabling toggle-button state (`aria-pressed`), extra event
     * listeners, test selectors, etc.
     */
    Element: HTMLButtonElement;
    Args: {
        /**
         * The `@disabled` describes why a button is disabled.
         * This information will appear in a focusable tooltip so that users may
         * understand why their button is disabled.
         *
         * Additionally, when clicking the button, the `@disabled` information will appear.
         *
         * Sets the `aria-disabled` attribute as well.
         *
         * The reason takes the place of the `@tooltip`, which does not render while the button is disabled.
         */
        disabled?: string | ComponentLike;
        /**
         * A short hint that shows on hover and on keyboard focus,
         * for example what an icon-only button does and its shortcut key.
         *
         * Screen readers get it as the description of the button.
         * Escape hides it until the pointer or the focus leaves.
         *
         * If `@disabled` is set, the `@disabled` reason takes the place of the tooltip:
         * the `@tooltip` does not render, for sighted users or for screen readers.
         */
        tooltip?: string | ComponentLike;
        /**
         * What action to perform upon click
         */
        onClick?: (event: Event) => void;
        /**
         * What colors to make the button.
         *
         * `bare` removes the button chrome entirely (background, border,
         * shadow) so the button aligns flush with surrounding content.
         */
        variant?: "danger" | "primary" | "secondary" | "default" | "bare" | undefined;
        /**
         * Content before the button contents (such as for an icon)
         *
         * The `<:start>` block should not be used if using this arg
         */
        start?: string;
        /**
         * Content after the button contents (such as for an icon)
         *
         * The `<:end>` block should not be used if using this arg
         */
        end?: string;
    };
    Blocks: {
        /**
         * Default content for button contents
         */
        default: [];
        /**
         * Default content for button contents
         */
        text: [];
        /**
         * Content before the button contents (such as for an icon)
         *
         * The `@start` arg should not be used if using this block
         */
        start: [];
        /**
         * Content after the button contents (such as for an icon)
         *
         * The `@end` arg should not be used if using this block
         */
        end: [];
    };
}
export declare const Button: TOC<Signature>;
//# sourceMappingURL=button.d.ts.map