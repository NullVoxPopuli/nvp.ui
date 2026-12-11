import "./variables.css";
import "./menu-button.css";
import type { Signature as ButtonSignature } from './button';
import type { MenuItems } from './menu';
import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";
/**
 * One action that a MenuButton can run.
 */
export interface MenuButtonAction {
    /**
     * Stable key for the action.
     *
     * The caller keeps it as the selected action,
     * for example in the URL or in local storage.
     */
    id: string;
    /**
     * Name of the action in the menu, for example "Squash and merge".
     */
    title: string;
    /**
     * Text of the main button while this action is the current one.
     *
     * Defaults to the `title`.
     */
    label?: string;
    /**
     * One short sentence under the title in the menu.
     */
    description?: string;
    /**
     * Shows the action in the menu, but it cannot become the current action.
     */
    disabled?: boolean;
}
export interface Signature {
    /**
     * The `role="group"` element around the two buttons.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * All actions, in menu order.
         *
         * The short form: MenuButton renders the main button text
         * and one menu item per action.
         * Leave it out and use the `default` and `menu` blocks for full control.
         */
        actions?: MenuButtonAction[];
        /**
         * The `id` of the current action, which the main button runs.
         *
         * The caller owns this value, so it can live in the URL or in local storage.
         * An unknown or missing id falls back to the first action.
         */
        selected?: string;
        /**
         * Called when the user picks an action in the menu.
         *
         * Picking an action does not run it.
         * Pass the new `id` back in as `@selected` to change the main button.
         */
        onSelect?: (action: MenuButtonAction) => void;
        /**
         * Called when the user clicks the main button.
         *
         * The caller owns the current action (`@selected`),
         * so it already knows which action to run.
         */
        onClick?: (event: Event) => void;
        /**
         * Accessible name of the group, for example "Merge".
         */
        label: string;
        /**
         * Accessible name of the button that opens the menu,
         * for example "Choose merge method".
         *
         * The menu gets the same name.
         */
        menuLabel: string;
        /**
         * What colors to make the two buttons.
         */
        variant?: ButtonSignature["Args"]["variant"];
        /**
         * The `@disabled` describes why the whole control is disabled.
         *
         * The main button stays focusable and shows the reason, like `<Button>`.
         * The caret button cannot be focused or opened.
         */
        disabled?: ButtonSignature["Args"]["disabled"];
    };
    Blocks: {
        /**
         * The content of the main button.
         *
         * Defaults to the `label` or `title` of the current action.
         */
        default: [];
        /**
         * The menu items, in place of the items made from `@actions`.
         *
         * The same items as `<Menu>`, plus `Choice`:
         * an item with a check mark, a title and a description.
         */
        menu: [MenuButtonItems];
    };
}
export interface ChoiceSignature {
    Element: HTMLButtonElement;
    Args: {
        /**
         * Shows the check mark, and sets `aria-checked`.
         */
        checked: boolean;
        /**
         * One short sentence under the title.
         */
        description?: string;
        /**
         * Keeps the item in the menu, but a click on it does nothing,
         * and the menu stays open.
         */
        disabled?: boolean;
        /**
         * Called when the user picks the item.
         */
        onSelect?: () => void;
    };
    Blocks: {
        /**
         * The title of the item, which is also its accessible name.
         */
        default: [];
    };
}
export interface MenuButtonItems extends MenuItems {
    Choice: ComponentLike<ChoiceSignature>;
}
export declare const MenuButton: TOC<Signature>;
//# sourceMappingURL=menu-button.d.ts.map