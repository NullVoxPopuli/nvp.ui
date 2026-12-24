import "./variables.css";
import "./focus.css";
import "./toast.css";
import type { TOC } from "@ember/component/template-only";
export interface ToasterSignature {
    /**
     * The region that holds the toasts.
     * It is in the top layer, so no parent clips it.
     */
    Element: HTMLElement;
    Args: {
        /**
         * The name of the region for screen readers.
         * Default: `"Notifications"`.
         */
        label?: string;
        /**
         * The corner of the window for the toasts.
         * Default: `"bottom-end"`.
         */
        position?: "top-start" | "top-end" | "bottom-start" | "bottom-end";
    };
    Blocks: {
        /**
         * The `<Toast>` components.
         */
        default: [];
    };
}
export type DismissReason = "timeout" | "dismiss";
export interface ToastSignature {
    /**
     * One toast, an item in the list of the `<Toaster>`.
     */
    Element: HTMLLIElement;
    Args: {
        /**
         * Called when the toast must go away.
         * The caller removes the toast.
         *
         * The reason is `"timeout"` when the time is over,
         * and `"dismiss"` when the user clicks the dismiss button or presses Escape.
         */
        onDismiss: (reason: DismissReason) => void;
        /**
         * How many milliseconds the toast shows. Default: `5000`.
         *
         * The time stops while the pointer is on the toast,
         * or while the focus is in it.
         * `Infinity` keeps the toast until the user dismisses it.
         */
        duration?: number;
        /**
         * The icon of the toast and its color. Default: `"info"`.
         */
        variant?: "info" | "success";
        /**
         * The name of the dismiss button for screen readers.
         * Default: `"Dismiss"`.
         */
        dismissLabel?: string;
    };
    Blocks: {
        /**
         * The message.
         */
        default: [];
    };
}
/**
 * The place on the page for toasts.
 * Render it once, for example in the application template,
 * and put each `<Toast>` in it.
 *
 * The list is a polite live region:
 * a screen reader reads each new toast when the user is idle.
 *
 * Toasts with the same variant and message show as one stack,
 * with a count on the toast in front.
 */
export declare const Toaster: TOC<ToasterSignature>;
/**
 * A short message that goes away by itself.
 * Use it for news that the user can miss, for example "Saved".
 *
 * For an error, use a `<StatusBar>`: an error stays until the user reads it.
 */
export declare const Toast: TOC<ToastSignature>;
//# sourceMappingURL=toast.d.ts.map