import type { ShaderOptions } from "./shader-canvas.ts";
export type SpaceScene = "starfield" | "nebula";
export declare function startSpaceShader(canvas: HTMLCanvasElement, scene: SpaceScene, options: ShaderOptions): {
    set(settings: import("./shader-canvas.ts").ShaderSettings): void;
    stop(): void;
};
//# sourceMappingURL=space-shaders.d.ts.map