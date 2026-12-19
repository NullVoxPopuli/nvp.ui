import "./variables.css";
import "./focus.css";
import "./-private/kbd-hints.css";
import "./menu.css";
import type { TOC } from "@ember/component/template-only";
import type { ComponentLike, ModifierLike } from "@glint/template";
/**
 * The items that `<menu.Content>` yields.
 */
export interface MenuItems {
    Item: ComponentLike<{
        Element: HTMLButtonElement;
        Args: {
            onSelect?: (event: Event) => void;
        };
        Blocks: {
            default: [];
        };
    }>;
    LinkItem: ComponentLike<{
        Element: HTMLAnchorElement;
        Args: {
            href: string;
        };
        Blocks: {
            default: [];
        };
    }>;
    Separator: ComponentLike<{
        Element: HTMLDivElement;
    }>;
}
export interface Signature {
    Element: null;
    Args: {
        /**
         * Color variant for the trigger button.
         *
         * `bare` removes the button chrome entirely (background, border,
         * shadow) so the trigger can align with surrounding content —
         * e.g. as a sidebar's account switcher.
         */
        variant?: "primary" | "secondary" | "danger" | "default" | "bare";
        /**
         * Placement of the menu content relative to the trigger.
         * Uses floating-ui placement values.
         *
         * Defaults to "bottom-start" (aligned with the left edge of the trigger).
         */
        placement?: string;
    };
    Blocks: {
        default: [
            {
                Trigger: ComponentLike<{
                    Element: HTMLButtonElement;
                    Blocks: {
                        default: [];
                    };
                }>;
                /**
                 * Makes any button the trigger, for example a `<Button>`
                 * that is one part of a larger control.
                 *
                 * The button gets no menu trigger styles,
                 * so it keeps its own look.
                 */
                trigger: ModifierLike<{
                    Element: HTMLElement;
                }>;
                Content: ComponentLike<{
                    Element: HTMLDivElement;
                    Blocks: {
                        default: [MenuItems];
                    };
                }>;
            }
        ];
    };
}
export declare const Menu: TOC<Signature>;
//# sourceMappingURL=menu.d.ts.map