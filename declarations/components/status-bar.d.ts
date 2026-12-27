import "./variables.css";
import "./focus.css";
import "./status-bar.css";
import type { TOC } from "@ember/component/template-only";
export interface Signature {
    /**
     * The bar. Place it where the status belongs,
     * for example at the bottom of a panel.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * What kind of message the bar shows. Default: `"info"`.
         *
         * Screen readers read an `"error"` at once (`role="alert"`).
         * They read the other kinds when the user is idle (`role="status"`).
         *
         * A `"progress"` bar shows a spinner.
         */
        variant?: "info" | "progress" | "success" | "error";
        /**
         * Called when the user clicks the dismiss button.
         * Without `@onDismiss`, the bar has no dismiss button.
         *
         * The bar does not hide itself:
         * the caller removes the message.
         */
        onDismiss?: () => void;
        /**
         * The name of the dismiss button for screen readers.
         * Default: `"Dismiss"`.
         */
        dismissLabel?: string;
        /**
         * Fade the bar out this many milliseconds after its content last changed.
         * New content shows the bar again.
         *
         * An `"error"` does not fade.
         * Without `@fadeAfter`, the bar does not fade.
         */
        fadeAfter?: number;
    };
    Blocks: {
        /**
         * The message.
         */
        default: [];
    };
}
/**
 * A bar with one message: information, progress, success or an error.
 *
 * The caller owns the message.
 * The bar shows it, and tells `@onDismiss` when the user dismisses it.
 */
export declare const StatusBar: TOC<Signature>;
//# sourceMappingURL=status-bar.d.ts.map