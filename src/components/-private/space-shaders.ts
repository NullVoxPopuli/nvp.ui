export type SpaceScene = "starfield" | "nebula";

/**
 * What the canvas does now. The component puts it on `data-state`.
 *
 * - running: frames draw on each animation frame
 * - paused: the canvas is off screen, so no frames draw
 * - still: one frame, for `prefers-reduced-motion: reduce`
 * - unsupported: no WebGL, so the CSS background shows
 */
export type ShaderState = "running" | "paused" | "still" | "unsupported";

const VERTEX = `
attribute vec2 a_position;

void main() {
  gl_Position = vec4(a_position, 0.0, 1.0);
}
`;

/**
 * Helpers that every scene uses.
 *
 * `uv` is centered, and its y axis goes from -0.5 to 0.5,
 * so a circle stays round on a wide canvas.
 *
 * The noise is 3D gradient noise.
 * Value noise shows its square grid, and 2D noise has a seam
 * when it wraps around a circle.
 * Each octave turns, so the octaves do not line up on one grid.
 */
const COMMON = `
precision highp float;

uniform vec2 u_resolution;
uniform float u_time;
uniform vec3 u_color;
uniform vec3 u_accent;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

vec3 hash3(vec3 p) {
  p = fract(p * vec3(0.1031, 0.1030, 0.0973));
  p += dot(p, p.yxz + 33.33);
  return fract((p.xxy + p.yxx) * p.zyx) * 2.0 - 1.0;
}

float gradient(vec3 cell, vec3 f, vec3 corner) {
  return dot(hash3(cell + corner), f - corner);
}

float noise3(vec3 p) {
  vec3 i = floor(p);
  vec3 f = fract(p);
  vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);

  return mix(
    mix(
      mix(gradient(i, f, vec3(0.0, 0.0, 0.0)), gradient(i, f, vec3(1.0, 0.0, 0.0)), u.x),
      mix(gradient(i, f, vec3(0.0, 1.0, 0.0)), gradient(i, f, vec3(1.0, 1.0, 0.0)), u.x),
      u.y
    ),
    mix(
      mix(gradient(i, f, vec3(0.0, 0.0, 1.0)), gradient(i, f, vec3(1.0, 0.0, 1.0)), u.x),
      mix(gradient(i, f, vec3(0.0, 1.0, 1.0)), gradient(i, f, vec3(1.0, 1.0, 1.0)), u.x),
      u.y
    ),
    u.z
  );
}

const mat3 TURN = mat3(0.00, 0.80, 0.60, -0.80, 0.36, -0.48, -0.60, -0.48, 0.64);

/**
 * About 0 to 1, with most values near 0.5.
 */
float fbm3(vec3 p) {
  float value = 0.0;
  float amplitude = 0.5;

  for (int i = 0; i < 6; i++) {
    value += amplitude * noise3(p);
    p = TURN * p * 2.03;
    amplitude *= 0.5;
  }

  return 0.5 + value;
}

/**
 * One star in some of the cells of a grid.
 * The glow ends inside the cell, so no star is cut at a cell edge.
 */
vec3 stars(vec2 p, float t) {
  vec2 cell = floor(p);
  vec2 local = fract(p) - 0.5;
  float n = hash(cell);
  vec2 offset = (vec2(n, fract(n * 34.0)) - 0.5) * 0.4;
  float d = length(local - offset);
  float size = fract(n * 345.32);
  float glow = 0.03 * size / d * smoothstep(0.3, 0.05, d);
  float twinkle = 0.6 + 0.4 * sin(t * 3.0 + n * 6.2831);
  float present = step(0.55, fract(n * 91.7));
  vec3 tint = mix(vec3(0.7, 0.8, 1.0), vec3(1.0, 0.85, 0.7), fract(n * 567.0));

  return tint * glow * twinkle * present;
}

/**
 * Light can add up past 1.0, so this rolls it off instead of a hard clip.
 */
vec3 tonemap(vec3 light) {
  return 1.0 - exp(-light);
}

vec2 centered() {
  return (gl_FragCoord.xy - 0.5 * u_resolution) / u_resolution.y;
}
`;

/**
 * Layers of stars that come closer and fade in,
 * like a slow flight through space.
 */
const STARFIELD = `
void main() {
  vec2 uv = centered();
  float t = u_time;
  vec3 color = vec3(0.01, 0.01, 0.03);

  for (int i = 0; i < 4; i++) {
    float layer = float(i);
    float depth = fract(layer * 0.25 + t * 0.02);
    float scale = mix(24.0, 1.0, depth);
    float fade = depth * smoothstep(1.0, 0.85, depth);

    color += stars(uv * scale + layer * 453.2, t) * fade;
  }

  color += u_color * 0.05 * (1.0 - length(uv));

  gl_FragColor = vec4(color, 1.0);
}
`;

/**
 * An emission nebula: two kinds of glowing gas, with dark dust in front.
 *
 * - The gas is noise that warps itself, so it folds into wisps
 * - Time moves through the third noise axis, so the gas changes shape, not place
 * - The dust hides the gas and the stars behind it
 */
const NEBULA = `
void main() {
  vec2 uv = centered();
  float t = u_time * 0.015;
  vec3 p = vec3(uv * 1.8, t);

  vec3 warp = vec3(fbm3(p + vec3(0.0, 0.0, 0.0)), fbm3(p + vec3(5.2, 1.3, 2.8)), 0.0);
  float gas = fbm3(p + 1.6 * warp - 0.8);
  float glow = fbm3(p * 1.7 + 2.2 * warp + vec3(3.1, 7.4, 1.9));
  float dust = fbm3(p * 2.6 + 0.6 * warp + vec3(9.1, 2.3, 4.7));

  float body = smoothstep(0.35, 0.85, gas);
  float bright = smoothstep(0.55, 0.9, glow) * body;
  float shade = smoothstep(0.5, 0.75, dust);

  vec3 light = u_color * body * body * 1.6;
  light += u_accent * bright * 1.4;
  light += vec3(1.0, 0.95, 0.9) * pow(bright, 3.0) * 0.6;
  light *= 1.0 - 0.85 * shade;

  vec3 back = stars(uv * 30.0, u_time) + stars(uv * 75.0 + 17.0, u_time) * 0.6;
  light += back * (1.0 - shade) * (1.0 - body * 0.6);
  light += stars(uv * 9.0 + 41.0, u_time) * 0.9;

  gl_FragColor = vec4(tonemap(light * 1.2) + vec3(0.004, 0.002, 0.012), 1.0);
}
`;

const SCENES: Record<SpaceScene, string> = {
  starfield: STARFIELD,
  nebula: NEBULA,
};

/**
 * Sharp enough for text-sized details.
 * A higher pixel ratio costs a lot of GPU time on a large canvas.
 */
const MAX_PIXEL_RATIO = 1.5;

/**
 * The time of the frame that shows under `prefers-reduced-motion: reduce`.
 * At zero, the starfield layers all start at one depth.
 */
const STILL_TIME = 40;

export interface ShaderSettings {
  speed: number;
}

interface Options extends ShaderSettings {
  scene: SpaceScene;
  onState: (state: ShaderState) => void;
}

function compile(gl: WebGLRenderingContext, type: number, source: string) {
  const shader = gl.createShader(type);

  if (!shader) return null;

  gl.shaderSource(shader, source);
  gl.compileShader(shader);

  if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
    console.error(`nvp.ui Space: ${gl.getShaderInfoLog(shader) ?? "shader did not compile"}`);
    gl.deleteShader(shader);

    return null;
  }

  return shader;
}

function link(gl: WebGLRenderingContext, scene: SpaceScene) {
  const vertex = compile(gl, gl.VERTEX_SHADER, VERTEX);
  const fragment = compile(gl, gl.FRAGMENT_SHADER, COMMON + SCENES[scene]);

  if (!vertex || !fragment) return null;

  const program = gl.createProgram();

  if (!program) return null;

  gl.attachShader(program, vertex);
  gl.attachShader(program, fragment);
  gl.linkProgram(program);
  gl.deleteShader(vertex);
  gl.deleteShader(fragment);

  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    console.error(`nvp.ui Space: ${gl.getProgramInfoLog(program) ?? "program did not link"}`);
    gl.deleteProgram(program);

    return null;
  }

  return program;
}

/**
 * Parses the `rgb()` that getComputedStyle gives for a color,
 * into 0 to 1 channels for a `vec3` uniform.
 */
function readColor(style: CSSStyleDeclaration, name: string, fallback: number[]) {
  const value = style.getPropertyValue(name).trim();

  if (!value) return fallback;

  const probe = document.createElement("canvas").getContext("2d");

  if (!probe) return fallback;

  probe.fillStyle = value;
  probe.fillRect(0, 0, 1, 1);

  const pixel = probe.getImageData(0, 0, 1, 1).data;

  return [(pixel[0] ?? 0) / 255, (pixel[1] ?? 0) / 255, (pixel[2] ?? 0) / 255];
}

const NO_SHADER = {
  set() {},
  stop() {},
};

/**
 * Draws a scene into the canvas until `stop()` runs.
 *
 * - It draws only while the canvas is on screen
 * - It draws one still frame under `prefers-reduced-motion: reduce`
 * - It reads `--space-color` and `--space-accent-color` once, at the start
 * - `set()` changes the speed without a new shader
 */
export function startShader(canvas: HTMLCanvasElement, options: Options) {
  const gl = canvas.getContext("webgl", { antialias: false, alpha: false });
  const program = gl ? link(gl, options.scene) : null;

  if (!gl || !program) {
    options.onState("unsupported");

    return NO_SHADER;
  }

  const buffer = gl.createBuffer();

  /**
   * One triangle that covers the whole clip space.
   */
  gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);

  const position = gl.getAttribLocation(program, "a_position");

  gl.useProgram(program);
  gl.enableVertexAttribArray(position);
  gl.vertexAttribPointer(position, 2, gl.FLOAT, false, 0, 0);

  const resolution = gl.getUniformLocation(program, "u_resolution");
  const time = gl.getUniformLocation(program, "u_time");
  const style = getComputedStyle(canvas);

  gl.uniform3fv(
    gl.getUniformLocation(program, "u_color"),
    readColor(style, "--space-color", [0.45, 0.32, 0.9]),
  );
  gl.uniform3fv(
    gl.getUniformLocation(program, "u_accent"),
    readColor(style, "--space-accent-color", [0.95, 0.55, 0.35]),
  );

  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

  let speed = options.speed;
  let clock = STILL_TIME;
  let last: number | null = null;
  let frame = 0;
  let visible = false;
  let lost = false;

  function draw(seconds: number) {
    if (!gl || lost) return;

    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.uniform2f(resolution, canvas.width, canvas.height);
    gl.uniform1f(time, seconds);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }

  /**
   * The clock moves by the speed of each frame,
   * so a new speed does not make the scene jump.
   */
  function tick(now: number) {
    if (last !== null) clock += ((now - last) / 1000) * speed;

    last = now;
    draw(clock);
    frame = requestAnimationFrame(tick);
  }

  /**
   * Picks between animation, one still frame, and nothing,
   * each time the visibility or the motion preference changes.
   */
  function update() {
    cancelAnimationFrame(frame);
    frame = 0;
    last = null;

    if (lost) {
      options.onState("unsupported");
    } else if (reducedMotion.matches) {
      draw(STILL_TIME);
      options.onState("still");
    } else if (visible) {
      frame = requestAnimationFrame(tick);
      options.onState("running");
    } else {
      options.onState("paused");
    }
  }

  function resize(width: number, height: number) {
    const ratio = Math.min(window.devicePixelRatio || 1, MAX_PIXEL_RATIO);

    canvas.width = Math.max(1, Math.round(width * ratio));
    canvas.height = Math.max(1, Math.round(height * ratio));

    /**
     * A new size clears the canvas, so a still frame draws again.
     */
    if (reducedMotion.matches) draw(STILL_TIME);
  }

  const sizes = new ResizeObserver((entries) => {
    for (const entry of entries) {
      resize(entry.contentRect.width, entry.contentRect.height);
    }
  });

  const onScreen = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      visible = entry.isIntersecting;
    }

    update();
  });

  function onLost(event: Event) {
    event.preventDefault();
    lost = true;
    update();
  }

  resize(canvas.clientWidth, canvas.clientHeight);
  sizes.observe(canvas);
  onScreen.observe(canvas);
  reducedMotion.addEventListener("change", update);
  canvas.addEventListener("webglcontextlost", onLost);
  update();

  return {
    set(settings: ShaderSettings) {
      speed = settings.speed;
    },

    stop() {
      cancelAnimationFrame(frame);
      sizes.disconnect();
      onScreen.disconnect();
      reducedMotion.removeEventListener("change", update);
      canvas.removeEventListener("webglcontextlost", onLost);
      gl.deleteBuffer(buffer);
      gl.deleteProgram(program);
    },
  };
}
