import type { ShaderOptions } from "../-private/shader-canvas.ts";
/**
 * The uniforms for a progress from 0 to 100, or `undefined` to spin.
 */
export declare function loadingFloats(progress: number | undefined): {
    u_spin: number;
    u_progress: number;
};
export declare function startLoadingShader(canvas: HTMLCanvasElement, options: ShaderOptions): {
    set(settings: import("../-private/shader-canvas.ts").ShaderSettings): void;
    stop: () => void;
    destroy(): void;
};
//# sourceMappingURL=shader.d.ts.map