import type { ShaderOptions } from "./shader-canvas.ts";
/**
 * The uniforms for a progress from 0 to 100, or `undefined` to spin.
 */
export declare function loadingFloats(progress: number | undefined): {
    u_spin: number;
    u_progress: number;
};
export declare function startLoadingShader(canvas: HTMLCanvasElement, options: ShaderOptions): {
    set(settings: import("./shader-canvas.ts").ShaderSettings): void;
    stop(): void;
};
//# sourceMappingURL=loading-shader.d.ts.map