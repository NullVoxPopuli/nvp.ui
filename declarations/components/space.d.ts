import "./variables.css";
import "./space.css";
import type { SpaceScene } from "./-private/space-shaders.ts";
import type { TOC } from "@ember/component/template-only";
export interface SpaceSignature {
    /**
     * A block `<div>` that holds the canvas and the content.
     * Give it a size, for example a `min-height`.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * The shader to draw. Default: `"starfield"`.
         *
         * - starfield: stars that slowly come closer
         * - nebula: glowing gas and dark dust in front of the stars
         */
        scene?: SpaceScene;
        /**
         * A multiplier for the speed of the animation. Default: `1`.
         */
        speed?: number;
    };
    Blocks: {
        /**
         * The content in front of the scene.
         */
        default: [];
    };
}
/**
 * An animated space scene behind some content, drawn by a WebGL shader.
 *
 * The canvas is `aria-hidden`, so screen readers only see the content.
 *
 * The shader draws only while the canvas is on screen.
 * Under `prefers-reduced-motion: reduce`, it draws one still frame.
 * Without WebGL, a CSS gradient shows instead.
 */
export declare const Space: TOC<SpaceSignature>;
//# sourceMappingURL=space.d.ts.map