import "./variables.css";
import "./banner.css";
import type { TOC } from "@ember/component/template-only";
export interface Signature {
    /**
     * A band across the middle of the window, in front of the page.
     * The page under it still takes the clicks.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * Shows the message. The banner fades in and out.
         *
         * You own the time: set it back to `false` when the message must go away.
         */
        isShowing: boolean;
        /**
         * The color of the edges. Default: `"info"`.
         */
        variant?: "info" | "success";
    };
    Blocks: {
        /**
         * The message. Keep it short: the banner is for a confirmation
         * that the user cannot miss, for example "URL copied to clipboard".
         */
        default: [];
    };
}
/**
 * The banner stays in the page while it is hidden,
 * so that screen readers know the live region before the message shows.
 */
export declare const Banner: TOC<Signature>;
//# sourceMappingURL=banner.d.ts.map