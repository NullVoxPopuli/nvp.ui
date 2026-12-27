import "./variables.css";
import "./badge.css";
import type { Signature as ButtonSignature } from './button';
import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";
export interface BadgeSignature {
    Element: HTMLSpanElement;
    Args: {
        /**
         * What colors to make the badge.
         */
        variant?: "danger" | "primary" | "secondary" | "default" | undefined;
        /**
         * Content before the badge text, such as an icon.
         *
         * The `<:start>` block should not be used if using this arg
         */
        start?: string;
        /**
         * Content after the badge text, such as an icon.
         *
         * The `<:end>` block should not be used if using this arg
         */
        end?: string;
    };
    Blocks: {
        /**
         * The badge text
         */
        default: [];
        /**
         * Content before the badge text, such as an icon.
         *
         * The `@start` arg should not be used if using this block
         */
        start: [];
        /**
         * Content after the badge text, such as an icon.
         *
         * The `@end` arg should not be used if using this block
         */
        end: [];
        /**
         * A button on the side of the badge, for example to remove it.
         *
         * The block gets the nvp.ui `Button`, styled to fit the badge.
         * It takes the same args, such as `@onClick` and `@tooltip`.
         *
         * A button with only an icon needs an `aria-label`.
         */
        button: [Button: ComponentLike<ButtonSignature>];
    };
}
export declare const Badge: TOC<BadgeSignature>;
//# sourceMappingURL=badge.d.ts.map