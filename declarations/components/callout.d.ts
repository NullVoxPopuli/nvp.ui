import "./variables.css";
import "./callout.css";
import type { TOC } from "@ember/component/template-only";
export interface CalloutSignature {
    /**
     * The box around the icon, the title and the content.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * What kind of note this is. It sets the color, the icon and the default title.
         *
         * - `"tip"`: optional advice
         * - `"important"`: something the reader needs to know
         * - `"warning"`: something that can go wrong
         * - `"danger"`: something that can do harm, such as losing data
         */
        variant: "tip" | "important" | "warning" | "danger";
        /**
         * The text next to the icon.
         * Default: the name of the variant, such as `"Warning"`.
         */
        title?: string;
    };
    Blocks: {
        /**
         * The content, for example text, a list or code.
         */
        default: [];
    };
}
/**
 * A box that makes a part of the page stand out from the text around it.
 *
 * It is part of the content, so screen readers read it in its place on the page.
 * For a message about something that just happened, use a `<StatusBar>` or a `<Toast>`.
 */
export declare const Callout: TOC<CalloutSignature>;
//# sourceMappingURL=callout.d.ts.map