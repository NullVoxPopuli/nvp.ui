import type { ShaderOptions } from "../-private/shader-canvas.ts";
export type SpaceScene = "starfield" | "nebula";
export declare function startSpaceShader(canvas: HTMLCanvasElement, scene: SpaceScene, options: ShaderOptions): {
    set(settings: import("../-private/shader-canvas.ts").ShaderSettings): void;
    stop: () => void;
    destroy(): void;
};
//# sourceMappingURL=shaders.d.ts.map