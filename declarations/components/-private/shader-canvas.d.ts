/**
 * What the canvas does now. The components put it on `data-state`.
 *
 * - running: frames draw on each animation frame
 * - paused: the canvas is off screen, so no frames draw
 * - still: one frame, for `prefers-reduced-motion: reduce`
 * - unsupported: no WebGL, so the CSS fallback shows
 */
export type ShaderState = "running" | "paused" | "still" | "unsupported";
export interface ShaderSettings {
    speed: number;
    /**
     * Values for `float` uniforms, by uniform name.
     */
    floats?: Record<string, number>;
}
export interface ShaderOptions extends ShaderSettings {
    onState: (state: ShaderState) => void;
}
type RGB = [number, number, number];
export interface ShaderProgram {
    /**
     * The component name, for error messages.
     */
    name: string;
    /**
     * A fragment shader that reads `u_resolution` and `u_time`.
     */
    fragment: string;
    /**
     * A `vec3` uniform for each name, from a CSS variable on the canvas.
     */
    colors: Record<string, [variable: string, fallback: RGB]>;
    /**
     * A transparent canvas, with premultiplied alpha.
     */
    transparent?: boolean;
    /**
     * The `floats` that move to a new value over a few frames,
     * so a new value does not jump.
     */
    eased?: string[];
    maxPixelRatio: number;
    /**
     * The time of the frame that shows under `prefers-reduced-motion: reduce`.
     */
    stillTime: number;
}
/**
 * Draws a fragment shader into the canvas until `stop()` or `destroy()` runs.
 *
 * - It draws only while the canvas is on screen
 * - It draws one still frame under `prefers-reduced-motion: reduce`
 * - It reads the CSS colors once, at the start
 * - `set()` changes the speed and the floats without a new shader
 * - It starts again when the browser gives back a lost context
 */
export declare function startShader(canvas: HTMLCanvasElement, source: ShaderProgram, options: ShaderOptions): {
    set(settings: ShaderSettings): void;
    /**
     * Stops drawing, and keeps the context, so a new shader can draw on the same canvas.
     */
    stop: () => void;
    /**
     * Stops drawing, and gives the context back to the browser.
     * Browsers allow only a few WebGL contexts on a page,
     * and a page that adds and removes many canvases would run out.
     * The canvas cannot draw with WebGL after this.
     */
    destroy(): void;
};
export {};
//# sourceMappingURL=shader-canvas.d.ts.map