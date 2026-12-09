export type SpaceScene = "starfield" | "nebula" | "warp" | "black-hole";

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

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);

  return mix(
    mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
    mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),
    u.y
  );
}

float fbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.5;

  for (int i = 0; i < 5; i++) {
    value += amplitude * noise(p);
    p = p * 2.02 + vec2(1.7, 9.2);
    amplitude *= 0.5;
  }

  return value;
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
 * Gas clouds from noise that warps itself, with stars behind them.
 */
const NEBULA = `
void main() {
  vec2 uv = centered();
  float t = u_time;
  vec2 p = uv * 2.5;

  vec2 q = vec2(fbm(p + t * 0.03), fbm(p + vec2(5.2, 1.3) - t * 0.02));
  float f = fbm(p + 2.0 * q + t * 0.015);

  vec3 color = mix(vec3(0.02, 0.0, 0.06), u_color, clamp(f * f * 2.2, 0.0, 1.0));
  color = mix(color, u_accent, clamp(length(q) * 0.9 - 0.3, 0.0, 1.0) * 0.6);
  color *= f * 1.6;

  color += stars(uv * 28.0, t) * (1.0 - f);

  gl_FragColor = vec4(color, 1.0);
}
`;

/**
 * Streaks that rush out from the center, like a jump to light speed.
 *
 * The angle splits into an even count of rays,
 * so the seam of atan() is on a ray edge.
 */
const WARP = `
void main() {
  vec2 uv = centered();
  float t = u_time;
  float r = length(uv);
  float angle = atan(uv.y, uv.x) / 6.2831;
  vec3 color = vec3(0.0, 0.0, 0.02);

  for (int i = 0; i < 3; i++) {
    float layer = float(i);
    float rays = 64.0 + layer * 32.0;
    float ray = floor(angle * rays);
    float n = hash(vec2(ray, layer));

    float z = fract(n * 7.0 + t * (0.3 + n * 0.5));
    float head = z * z * 1.2;
    float tail = 0.02 + z * 0.35;
    float along = smoothstep(head - tail, head, r) * smoothstep(head + 0.01, head, r);
    float across = smoothstep(0.35, 0.0, abs(fract(angle * rays) - 0.5));
    float present = step(0.4, fract(n * 13.0));

    color += mix(u_color, u_accent, n) * along * across * present * z * 1.5;
  }

  color += u_accent * 0.015 / (r + 0.03);

  gl_FragColor = vec4(color, 1.0);
}
`;

/**
 * A dark disk, a bright ring of light around it,
 * and a tilted disk of gas with spiral arms.
 *
 * The disk turns at one speed for every radius.
 * A speed that grows near the middle winds the gas into thin rings over time.
 *
 * The near half of the disk (below the center) is in front of the hole.
 */
const BLACK_HOLE = `
void main() {
  vec2 uv = centered();
  float t = u_time;
  float r = length(uv);

  vec2 bent = uv + normalize(uv) * 0.01 / max(r, 0.05);
  vec3 back = vec3(0.005, 0.005, 0.015) + stars(bent * 26.0, t) * 0.8;

  vec2 disk = vec2(uv.x, uv.y * 3.2);
  float dr = length(disk);
  float swirl = atan(disk.y, disk.x) + t * 0.3 - dr * 4.0;
  float gas = fbm(vec2(cos(swirl), sin(swirl)) * (1.2 + dr * 2.5));
  float band = smoothstep(0.18, 0.28, dr) * smoothstep(0.85, 0.3, dr);
  vec3 front = mix(u_accent, u_color, smoothstep(0.2, 0.7, dr)) * band * gas * 2.2;

  float shadow = smoothstep(0.14, 0.17, r);
  float ring = 0.003 / abs(r - 0.165);
  float near = step(uv.y, 0.0);

  vec3 color = back * shadow + front * mix(shadow, 1.0, near);
  color += mix(u_accent, vec3(1.0), 0.5) * min(ring, 2.0) * (1.0 - near * band);

  gl_FragColor = vec4(color, 1.0);
}
`;

const SCENES: Record<SpaceScene, string> = {
  starfield: STARFIELD,
  nebula: NEBULA,
  warp: WARP,
  "black-hole": BLACK_HOLE,
};

/**
 * Sharp enough for text-sized details.
 * A higher pixel ratio costs a lot of GPU time on a large canvas.
 */
const MAX_PIXEL_RATIO = 1.5;

/**
 * The time of the frame that shows under `prefers-reduced-motion: reduce`.
 * At zero, the warp streaks all start at the center.
 */
const STILL_TIME = 40;

interface Options {
  scene: SpaceScene;
  speed: number;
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

/**
 * Draws a scene into the canvas until the returned function runs.
 *
 * - It draws only while the canvas is on screen
 * - It draws one still frame under `prefers-reduced-motion: reduce`
 * - It reads `--space-color` and `--space-accent-color` once, at the start
 */
export function startShader(canvas: HTMLCanvasElement, options: Options) {
  const gl = canvas.getContext("webgl", { antialias: false, alpha: false });
  const program = gl ? link(gl, options.scene) : null;

  if (!gl || !program) {
    options.onState("unsupported");

    return () => {};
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
  const startedAt = performance.now();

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

  function tick(now: number) {
    draw(STILL_TIME + ((now - startedAt) / 1000) * options.speed);
    frame = requestAnimationFrame(tick);
  }

  /**
   * Picks between animation, one still frame, and nothing,
   * each time the visibility or the motion preference changes.
   */
  function update() {
    cancelAnimationFrame(frame);
    frame = 0;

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

  return () => {
    cancelAnimationFrame(frame);
    sizes.disconnect();
    onScreen.disconnect();
    reducedMotion.removeEventListener("change", update);
    canvas.removeEventListener("webglcontextlost", onLost);
    gl.deleteBuffer(buffer);
    gl.deleteProgram(program);
  };
}
