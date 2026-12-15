import { startShader } from "../-private/shader-canvas.ts";

import type { ShaderOptions } from "../-private/shader-canvas.ts";

/**
 * A ring of glowing plasma. A bright head goes around the ring,
 * and its tail fades from `u_color` to `u_accent`.
 *
 * When `u_spin` is 0, the head stops, and an arc from the top
 * fills clockwise to `u_progress` (0 to 1).
 *
 * - The ring is 3D noise sampled on a circle, so it has no seam
 * - Time moves through the third noise axis, so the plasma churns in place
 * - The glow ends before the edge of the canvas, so no square edge shows
 *
 * The canvas is transparent, and the color output is premultiplied.
 * Only the brightness rolls off, not each channel,
 * so the hue stays saturated on a light page.
 */
const FRAGMENT = `
precision highp float;

uniform vec2 u_resolution;
uniform float u_time;
uniform vec3 u_color;
uniform vec3 u_accent;
uniform float u_spin;
uniform float u_progress;

const float TAU = 6.28318530718;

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

float fbm(vec3 p) {
  return noise3(p) * 0.6 + noise3(p * 2.1 + 7.3) * 0.3 + noise3(p * 4.3 + 1.9) * 0.1;
}

void main() {
  float side = min(u_resolution.x, u_resolution.y);
  vec2 uv = (gl_FragCoord.xy - 0.5 * u_resolution) / side;
  float t = u_time;

  float r = length(uv);
  float angle = atan(uv.y, uv.x);
  vec2 around = vec2(cos(angle), sin(angle));

  float p = clamp(u_progress, 0.0, 1.0);
  float head = mix(0.25 * TAU - p * TAU, -t * 4.2, u_spin);
  float behind = fract((angle - head) / TAU);
  float trail = pow(1.0 - behind, 1.6);
  float span = max(p, 0.001);
  float filled = smoothstep(p, max(p - 0.06, p * 0.5) - 0.0001, behind) * (0.6 + 0.4 * (1.0 - behind / span));
  float tail = mix(filled, trail, u_spin) * smoothstep(0.0, 0.04, behind);

  float churn = fbm(vec3(around * 1.6, t * 1.3));
  float radius = 0.31 + 0.025 * churn * (0.4 + tail);
  float d = abs(r - radius);

  float width = mix(0.012, 0.045, tail);
  float core = smoothstep(width, 0.0, d);
  float glow = 0.0016 / (d * d + 0.0016);
  vec2 tip = uv - radius * vec2(cos(head), sin(head));
  float flare = 0.0009 / (dot(tip, tip) + 0.0009) * max(u_spin, step(0.001, p));

  float wisps = smoothstep(0.1, 0.6, fbm(vec3(around * 3.0 + r * 9.0, t * 2.0)) + 0.5);

  vec3 hue = mix(u_color, u_accent, smoothstep(0.0, 0.8, behind / mix(span, 1.0, u_spin)));
  float edge = smoothstep(0.5, 0.42, r);
  float light = (tail * (core * 3.0 + glow * 0.5 * wisps) + 0.18 * core) * edge;
  float spark = 1.0 - exp(-flare * edge);

  float alpha = 1.0 - exp(-light * 1.4);
  vec3 color = hue * alpha;
  color = mix(color, vec3(1.0), spark * 0.7);
  alpha = max(alpha, spark * 0.7);

  gl_FragColor = vec4(color, alpha);
}
`;

/**
 * Small canvases look soft at a pixel ratio below 2.
 */
const MAX_PIXEL_RATIO = 2;

/**
 * The head is at the upper left at this time,
 * so the still frame reads as a ring with a tail.
 */
const STILL_TIME = 0.4;

/**
 * The uniforms for a progress from 0 to 100, or `undefined` to spin.
 */
export function loadingFloats(progress: number | undefined) {
  if (progress === undefined) return { u_spin: 1, u_progress: 0 };

  return { u_spin: 0, u_progress: Math.min(Math.max(progress, 0), 100) / 100 };
}

export function startLoadingShader(canvas: HTMLCanvasElement, options: ShaderOptions) {
  return startShader(
    canvas,
    {
      name: "Loading",
      fragment: FRAGMENT,
      colors: {
        u_color: ["--loading-color", [0.55, 0.36, 0.96]],
        u_accent: ["--loading-accent-color", [0.13, 0.83, 0.93]],
      },
      transparent: true,
      eased: ["u_progress"],
      maxPixelRatio: MAX_PIXEL_RATIO,
      stillTime: STILL_TIME,
    },
    options,
  );
}
