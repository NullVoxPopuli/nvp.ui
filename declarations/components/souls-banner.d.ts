import "./variables.css";
import "./souls-banner.css";
import type { TOC } from "@ember/component/template-only";
export interface SoulsBannerSignature {
    /**
     * The `Banner` element: a dark band across the middle of the window.
     * The page under it still takes the clicks.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * Shows the message. The band fades in, then the message comes into focus and grows.
         *
         * You own the time: set it back to `false` when the message must go away.
         */
        isShowing: boolean;
        /**
         * The color of the message, as any CSS color.
         * Default: a red for "You died", brighter than the games for contrast.
         */
        color?: string;
        /**
         * Adds an echo: a faint copy of the message that grows and fades once,
         * each time the message shows. Default: `false`.
         */
        echo?: boolean;
    };
    Blocks: {
        /**
         * The message, for example "You died" or "Humanity restored".
         * It shows in capital letters, so write it in normal case for screen readers.
         */
        default: [];
    };
}
/**
 * A large message in a dark band, like the death screen of a soulslike game.
 *
 * The echo is `aria-hidden` and `inert`, so screen readers read the message once.
 */
export declare const SoulsBanner: TOC<SoulsBannerSignature>;
//# sourceMappingURL=souls-banner.d.ts.map