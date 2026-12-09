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
uniform float u_tilt;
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
 * The color of a black body at a temperature in kelvin,
 * from Tanner Helland's fit to the CIE data.
 */
vec3 blackbody(float kelvin) {
  float t = max(kelvin, 1000.0) / 100.0;
  vec3 c;

  c.r = t <= 66.0 ? 1.0 : 1.292936 * pow(t - 60.0, -0.1332047);
  c.g = t <= 66.0 ? 0.3900816 * log(t) - 0.6318414 : 1.1298909 * pow(t - 60.0, -0.0755148);
  c.b = t >= 66.0 ? 1.0 : (t <= 19.0 ? 0.0 : 0.5432068 * log(t - 10.0) - 1.1962541);

  return clamp(c, 0.0, 1.0);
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

/**
 * A jump through hyperspace: a tunnel of glowing gas,
 * streaks of light that rush past, and the destination star ahead.
 *
 * Each pixel looks down the tunnel and meets shells of gas at a few radii.
 * A shell meets the view ray at depth = radius / distance from the center,
 * so the near shells move faster than the far ones, as with real parallax.
 *
 * The gas noise takes the angle as cos and sin,
 * so it has no seam where atan() wraps.
 */
const WARP = `
void main() {
  vec2 uv = centered();
  float t = u_time;
  float r = max(length(uv), 0.0005);
  float angle = atan(uv.y, uv.x);
  vec3 white = vec3(0.8, 0.9, 1.0);
  vec3 light = vec3(0.0);

  for (int i = 0; i < 4; i++) {
    float layer = float(i);
    float radius = 1.0 + layer * 0.45;
    float depth = radius * 0.3 / r;
    float twist = angle + depth * 0.05 + t * (0.25 - layer * 0.04);
    vec3 p = vec3(cos(twist) * radius, sin(twist) * radius, depth * 0.3 + t * 2.0);

    float gas = fbm3(p * vec3(1.6, 1.6, 1.0) + layer * 7.3);
    float density = smoothstep(0.45, 0.85, gas);
    float fog = exp(-depth * 0.035);
    vec3 tint = mix(u_color, mix(u_accent, white, 0.5), smoothstep(0.6, 0.9, gas));

    light += tint * density * fog * (0.55 - layer * 0.08);
  }

  for (int i = 0; i < 3; i++) {
    float layer = float(i);
    float lanes = 60.0 + layer * 40.0;
    float lane = floor((angle / 6.2831 + 0.5) * lanes);
    float z = 0.3 / r * 3.0 + t * (6.0 + layer * 2.0) + hash(vec2(lane, layer)) * 9.0;
    float n = hash(vec2(lane, floor(z) + layer * 31.0));
    float m = fract(n * 47.3);

    float side = fract((angle / 6.2831 + 0.5) * lanes) - 0.5 - (m - 0.5) * 0.5;
    float across = smoothstep(0.2, 0.0, abs(side));
    float along = smoothstep(0.5 + m * 0.4, 0.0, fract(z)) * smoothstep(0.0, 0.04, fract(z));
    float present = step(0.7, n);
    float near = smoothstep(0.02, 0.25, r);

    light += mix(u_color * 1.5, white * 2.0, along) * along * across * present * near;
  }

  vec3 star = mix(u_accent, white, 0.7);
  float spikes = exp(-abs(uv.y) * 300.0) * exp(-abs(uv.x) * 5.0);
  spikes += exp(-abs(uv.x) * 300.0) * exp(-abs(uv.y) * 5.0);
  light += star * (0.0006 / (r * r) + exp(-r * 9.0) * 0.4 + spikes * 0.8);

  light *= 1.0 - 0.35 * dot(uv, uv);

  gl_FragColor = vec4(tonemap(light * 1.3), 1.0);
}
`;

/**
 * A black hole that bends light, traced one ray per pixel.
 *
 * Units are Schwarzschild radii, so the horizon is at r = 1.
 * Each ray steps back from the camera and bends toward the hole
 * with the acceleration that gives the path of light in the Schwarzschild metric:
 *
 *   a = -1.5 * h² * p / |p|⁵   (h = |p × v|, constant on the ray)
 *
 * From that alone come:
 *
 * - the shadow: rays that fall in
 * - the far side of the disk, bent over the top and under the bottom
 * - the thin ring of light at the edge of the shadow
 * - the sky, smeared into arcs and mirrored near the hole
 *
 * The disk is a thin disk from r = 3, the smallest stable orbit.
 *
 * - Its temperature follows the Novikov-Thorne profile
 * - Its light shifts by g = Doppler × gravity
 * - It shows at g × its temperature, and g⁴ × as bright
 * - So the side that moves toward the camera is blue and bright, and the other side is red and dim
 * - The gas orbits at the Kepler speed, faster near the middle
 */
const BLACK_HOLE = `
const float DISK_INNER = 3.0;
const float DISK_OUTER = 12.0;
const float PEAK_KELVIN = 4800.0;
const float FOV = 1.1;

vec3 skyStars(vec3 dir, float grid, float pixel) {
  vec3 p = dir * grid;
  vec3 cell = floor(p);
  vec3 offset = hash3(cell) * 0.35;
  float d = length(fract(p) - 0.5 - offset);
  float n = fract(hash3(cell + 17.0).x * 0.5 + 0.5);
  float width = max(pixel * grid * 0.7, 0.015);
  float present = step(0.9, n);
  float bright = pow(fract(n * 13.7), 4.0) * 3.0 + 0.3;
  float kelvin = mix(3000.0, 12000.0, fract(n * 71.3));

  return blackbody(kelvin) * present * bright * exp(-d * d / (width * width)) * 0.6;
}

/**
 * The sky behind the hole: a band of galaxy with dust lanes, and stars.
 * It is a function of direction only, so the lensing can bend it.
 */
vec3 sky(vec3 dir, float pixel) {
  vec3 plane = normalize(vec3(0.25, 1.0, 0.45));
  float height = dot(dir, plane);
  float band = exp(-height * height / 0.03);
  float core = exp(-dot(dir - normalize(vec3(-0.6, 0.1, 0.8)), dir - normalize(vec3(-0.6, 0.1, 0.8))) * 1.5);
  float clouds = fbm3(dir * 3.0);
  float dust = smoothstep(0.5, 0.7, fbm3(dir * 7.0 + 4.0));

  vec3 light = mix(vec3(0.45, 0.5, 0.65), vec3(1.0, 0.82, 0.6), core) * band * clouds * (0.25 + core * 0.6);
  light *= 1.0 - 0.8 * dust * band;
  light += u_color * pow(fbm3(dir * 1.6 + 9.0), 4.0) * 0.3;
  light += skyStars(dir, 70.0, pixel) + skyStars(dir, 160.0, pixel) * (0.3 + band * 1.2);

  return light;
}

/**
 * The pattern of the gas, turned by its orbit.
 *
 * Gas near the middle orbits faster, so over time the pattern winds up.
 * Two copies of the pattern take turns: each one winds for a while,
 * then fades out and starts over while the other one shows.
 */
float gasPattern(vec3 hit, float r, float phase, float seed) {
  float orbit = sqrt(0.5 / (r * r * r));
  float turn = -orbit * phase * 30.0;
  vec2 q = mat2(cos(turn), sin(turn), -sin(turn), cos(turn)) * hit.xz;

  float clumps = fbm3(vec3(q * 0.55, seed));
  float streaks = fbm3(vec3(normalize(q) * 2.2, r * 1.6 + seed));
  float rings = noise3(vec3(r * 2.5, seed, 0.0)) * 0.5 + 0.5;

  return clumps * 0.65 + streaks * 0.35 + (rings - 0.5) * 0.15;
}

vec4 diskAt(vec3 hit, vec3 dir) {
  float r = length(hit.xz);

  if (r < DISK_INNER || r > DISK_OUTER) return vec4(0.0);

  float cycle = 6.0;
  float a = fract(u_time / cycle);
  float b = fract(u_time / cycle + 0.5);
  float mixing = abs(2.0 * a - 1.0);
  float gas = mix(gasPattern(hit, r, a * cycle, 0.0), gasPattern(hit, r, b * cycle, 13.0), mixing);
  gas = smoothstep(0.25, 0.85, gas);

  float x = r / DISK_INNER;
  float profile = pow(x, -0.75) * pow(max(1.0 - sqrt(1.0 / x), 0.0), 0.25) / 0.49;
  float kelvin = PEAK_KELVIN * profile;

  float speed = sqrt(0.5 / (r - 1.0));
  float gamma = 1.0 / sqrt(1.0 - speed * speed);
  vec3 orbit = normalize(vec3(-hit.z, 0.0, hit.x));
  float doppler = 1.0 / (gamma * (1.0 - speed * dot(orbit, -dir)));
  float g = doppler * sqrt(1.0 - 1.0 / r);

  float seen = kelvin * g;
  float power = pow(seen / PEAK_KELVIN, 4.0);
  float fadeOut = smoothstep(DISK_OUTER, DISK_OUTER * 0.55, r);

  vec3 tint = blackbody(seen);
  tint = max(mix(vec3(dot(tint, vec3(0.3, 0.59, 0.11))), tint, 1.8), 0.0);
  vec3 light = tint * power * mix(0.25, 1.5, gas) * fadeOut * 0.9;
  float cover = clamp(fadeOut * mix(0.55, 1.0, gas), 0.0, 1.0);

  return vec4(light, cover);
}

void main() {
  vec2 uv = centered();
  float pixel = FOV / u_resolution.y;
  
  vec3 camera = 16.0 * vec3(0.0, sin(u_tilt), -cos(u_tilt));
  vec3 forward = normalize(-camera);
  vec3 right = vec3(1.0, 0.0, 0.0);
  vec3 up = cross(forward, right);

  vec3 pos = camera;
  vec3 vel = normalize(forward + (uv.x * right + uv.y * up) * FOV);
  float h2 = dot(cross(pos, vel), cross(pos, vel));

  vec3 light = vec3(0.0);
  float through = 1.0;
  bool fell = false;

  /**
   * Leapfrog steps keep the orbits near the hole from drifting.
   * Steps are short near the hole, where the path bends the most.
   */
  for (int i = 0; i < 320; i++) {
    float r = length(pos);

    if (r < 1.0) {
      fell = true;
      break;
    }

    if (r > 45.0 || through < 0.01) break;

    float dt = clamp(0.06 * r, 0.02, 2.0);
    vec3 mid = pos + vel * dt * 0.5;
    float rm = length(mid);
    vel += -1.5 * h2 * mid / (rm * rm * rm * rm * rm) * dt;
    vec3 next = mid + vel * dt * 0.5;

    if (pos.y * next.y < 0.0) {
      vec3 hit = mix(pos, next, pos.y / (pos.y - next.y));
      vec4 disk = diskAt(hit, normalize(vel));

      light += disk.rgb * through;
      through *= 1.0 - disk.a;
    }

    pos = next;
  }

  if (!fell) light += sky(normalize(vel), pixel) * through;

  gl_FragColor = vec4(tonemap(light * 1.4), 1.0);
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

export interface ShaderSettings {
  speed: number;

  /**
   * In degrees.
   */
  tilt: number;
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
 * - `set()` changes the speed and the tilt without a new shader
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
  const tilt = gl.getUniformLocation(program, "u_tilt");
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

  function applyTilt(degrees: number) {
    gl?.uniform1f(tilt, (degrees * Math.PI) / 180);
  }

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

  applyTilt(options.tilt);
  resize(canvas.clientWidth, canvas.clientHeight);
  sizes.observe(canvas);
  onScreen.observe(canvas);
  reducedMotion.addEventListener("change", update);
  canvas.addEventListener("webglcontextlost", onLost);
  update();

  return {
    set(settings: ShaderSettings) {
      speed = settings.speed;
      applyTilt(settings.tilt);

      if (reducedMotion.matches) draw(STILL_TIME);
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
