# Making shaders

[Space](/Docs/11-effects/space) has two scenes, but there are many more shaders out there than that.
A shader is a small program that runs on the GPU and picks the color of each pixel. This page is about how to draw your own, and where to find more.

## Your own shader

All a fragment shader needs is a `<canvas>`, a WebGL context, and one triangle that covers the canvas. The setup goes in a modifier, so that it starts when the canvas renders, and stops when the canvas goes away.

```gjs live preview no-shadow
import { modifier } from "ember-modifier";

<template>
  <canvas class="waves" aria-hidden="true" {{shader WAVES}}></canvas>

  <style>
    @scope {
      .waves {
        display: block;
        width: 100%;
        height: 12rem;
        border-radius: 0.5rem;
      }
    }
  </style>
</template>

const WAVES = `
  precision mediump float;
  uniform vec2 u_resolution;
  uniform float u_time;

  void main() {
    vec2 uv = gl_FragCoord.xy / u_resolution;
    float wave = sin(uv.x * 6.0 + u_time) * 0.1 + sin(uv.x * 11.0 - u_time * 0.7) * 0.05;
    float band = smoothstep(0.2, 0.0, abs(uv.y - 0.5 - wave));
    vec3 color = mix(vec3(0.02, 0.0, 0.08), vec3(0.45, 0.32, 0.9), band);

    gl_FragColor = vec4(color, 1.0);
  }
`;

const shader = modifier((canvas, [source]) => {
  const gl = canvas.getContext("webgl");

  if (!gl) return;

  const program = gl.createProgram();

  for (const [type, code] of [
    [gl.VERTEX_SHADER, "attribute vec2 p; void main() { gl_Position = vec4(p, 0.0, 1.0); }"],
    [gl.FRAGMENT_SHADER, source],
  ]) {
    const part = gl.createShader(type);

    gl.shaderSource(part, code);
    gl.compileShader(part);
    gl.attachShader(program, part);
  }

  gl.bindAttribLocation(program, 0, "p");
  gl.linkProgram(program);
  gl.useProgram(program);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0);
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);

  const resolution = gl.getUniformLocation(program, "u_resolution");
  const time = gl.getUniformLocation(program, "u_time");
  const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
  let frame = 0;

  function draw(now) {
    if (canvas.width !== canvas.clientWidth) canvas.width = canvas.clientWidth;
    if (canvas.height !== canvas.clientHeight) canvas.height = canvas.clientHeight;
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.uniform2f(resolution, canvas.width, canvas.height);
    gl.uniform1f(time, now / 1000);
    gl.drawArrays(gl.TRIANGLES, 0, 3);

    if (!still) frame = requestAnimationFrame(draw);
  }

  frame = requestAnimationFrame(draw);

  return () => cancelAnimationFrame(frame);
});
```

Most of the shaders you'll find on the web use the same inputs: the size of the canvas, and the time. To use one, paste its fragment shader into the string, and rename the inputs to match. Shadertoy, for example, calls them `iResolution` and `iTime`, and its entry point is `mainImage`. The examples below have a modifier that does this for you.

Before shipping a shader:

- Give the canvas `aria-hidden="true"`, and keep text in the page, rather than in the shader
- With `prefers-reduced-motion: reduce`, draw one frame and stop
- Stop the animation when the canvas is off screen. [Space](/Docs/11-effects/space) uses an `IntersectionObserver` for this
- Read the license of the shader. A lot of shaders on the web are free to look at, but not free to use

## Examples

These are the kinds of shaders you'll find in the collections below: soft gradients for a page background, plasma, liquid blobs, and dot patterns.

Each example is in the Shadertoy format, which is a `mainImage` function that reads `iResolution` and `iTime`. The `shadertoy` modifier adds those inputs, and a `main` that calls `mainImage`, so you can paste in a Shadertoy shader as it is.

Light rays is from the home page of [ember-primitives](https://ember-primitives.pages.dev/) (MIT), without the pointer effects.

```gjs live preview no-shadow
import { modifier } from "ember-modifier";

<template>
  <div class="examples">
    {{#each EXAMPLES as |example|}}
      <figure>
        <canvas aria-hidden="true" {{shadertoy example.source}}></canvas>
        <figcaption>{{example.name}}</figcaption>
      </figure>
    {{/each}}
  </div>

  <style>
    @scope {
      .examples {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(14rem, 1fr));
        gap: 1rem;
      }

      figure {
        margin: 0;
      }

      canvas {
        display: block;
        width: 100%;
        height: 10rem;
        border-radius: 0.5rem;
      }

      figcaption {
        margin-block-start: 0.25rem;
      }
    }
  </style>
</template>

const EXAMPLES = [
  {
    name: "Mesh gradient",
    source: `
      vec3 blob(vec2 uv, vec2 at, vec3 color, inout float total) {
        float weight = 1.0 / pow(length(uv - at) + 0.05, 3.0);
        total += weight;
        return color * weight;
      }

      void mainImage(out vec4 fragColor, in vec2 fragCoord) {
        vec2 uv = fragCoord / iResolution.xy;
        float t = iTime * 0.4;
        float total = 0.0;
        vec3 color = vec3(0.0);

        color += blob(uv, vec2(0.2 + 0.1 * sin(t), 0.3 + 0.2 * cos(t * 0.7)), vec3(0.45, 0.32, 0.9), total);
        color += blob(uv, vec2(0.8 + 0.1 * cos(t * 0.8), 0.7 + 0.2 * sin(t)), vec3(0.95, 0.55, 0.35), total);
        color += blob(uv, vec2(0.5 + 0.3 * sin(t * 0.5), 0.9 + 0.1 * cos(t)), vec3(0.2, 0.7, 0.8), total);
        color += blob(uv, vec2(0.6 + 0.2 * cos(t * 0.6), 0.1 + 0.1 * sin(t)), vec3(0.9, 0.3, 0.55), total);

        float grain = fract(sin(dot(fragCoord, vec2(12.9898, 78.233))) * 43758.5453) * 0.04;

        fragColor = vec4(color / total + grain, 1.0);
      }
    `,
  },
  {
    name: "Plasma",
    source: `
      void mainImage(out vec4 fragColor, in vec2 fragCoord) {
        vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y * 4.0;
        float t = iTime * 0.6;
        float v = sin(uv.x + t) + sin(uv.y * 1.3 - t) + sin(length(uv + vec2(sin(t), cos(t))) * 2.0);
        float s = 0.5 + 0.5 * sin(v * 2.0);
        vec3 color = mix(vec3(0.04, 0.02, 0.12), vec3(0.45, 0.32, 0.9), s);
        color = mix(color, vec3(0.95, 0.55, 0.35), smoothstep(0.75, 1.0, s));

        fragColor = vec4(color, 1.0);
      }
    `,
  },
  {
    name: "Liquid blobs",
    source: `
      void mainImage(out vec4 fragColor, in vec2 fragCoord) {
        vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
        float field = 0.0;

        for (int i = 0; i < 5; i++) {
          float k = float(i);
          vec2 at = 0.3 * vec2(sin(iTime * (0.5 + k * 0.13) + k), cos(iTime * (0.4 + k * 0.11) + k * 2.0));
          field += 0.012 / dot(uv - at, uv - at);
        }

        float inside = smoothstep(0.95, 1.05, field);
        float rim = smoothstep(0.7, 1.0, field) - inside;
        vec3 color = mix(vec3(0.03, 0.02, 0.08), vec3(0.45, 0.32, 0.9), inside);

        fragColor = vec4(color + rim * vec3(0.95, 0.55, 0.35), 1.0);
      }
    `,
  },
  {
    name: "Dot ripple",
    source: `
      void mainImage(out vec4 fragColor, in vec2 fragCoord) {
        float cell = 14.0;
        vec2 center = (floor(fragCoord / cell) + 0.5) * cell;
        float d = length(center - 0.5 * iResolution.xy) / iResolution.y;
        float size = 0.5 + 0.5 * sin(d * 18.0 - iTime * 2.5);
        float disc = smoothstep(1.0, 0.0, length(fragCoord - center) - size * cell * 0.4);
        vec3 color = mix(vec3(0.03, 0.02, 0.08), vec3(0.2, 0.7, 0.8), disc);

        fragColor = vec4(color, 1.0);
      }
    `,
  },
  {
    name: "Light rays",
    source: `
      // Sizes are in pixels of a 1460 by 600 design. Each beam fans out from ORIGIN, above the top edge.
      const vec2 ORIGIN = vec2(667.0, -585.0);

      float hash(vec2 p) {
        vec3 p3 = fract(vec3(p.xyx) * 0.1031);
        p3 += dot(p3, p3.yzx + 33.33);
        return fract((p3.x + p3.y) * p3.z);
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

      // Below 900 pixels wide, the beams stop shrinking and the sides are cut off.
      vec2 toDesign(vec2 fragCoord) {
        float scale = max(iResolution.x, 900.0) / 1460.0;

        return vec2(
          (fragCoord.x - 0.5 * iResolution.x) / scale + 730.0,
          (1.0 - fragCoord.y / iResolution.y) * 600.0
        );
      }

      float topEdgeX(vec2 p) {
        return ORIGIN.x + (p.x - ORIGIN.x) / (p.y - ORIGIN.y) * -ORIGIN.y;
      }

      vec3 beam(vec2 p, float x0, float w0, float spread, vec3 color, float len, float power, float rise, float seed) {
        float t = iTime;

        x0 += 22.0 * sin(t * 0.31 + seed * 5.0);

        float slope = (x0 - ORIGIN.x) / -ORIGIN.y + 0.06 * sin(t * 0.23 + seed * 3.1) + 0.03 * sin(t * 0.41 + seed * 1.7);
        float width = max(4.0, w0 + spread * p.y);
        float across = (p.x - (x0 + slope * p.y)) / width + 0.12 * sin(p.y * 0.012 - t * 1.3 + seed * 4.0);
        float light = exp(-across * across) * exp(-pow(p.y / len, power));

        float wide = noise(vec2(across * 1.7 + seed * 17.0 + t * 0.15, t * 0.5 + seed));
        float fine = noise(vec2(across * 3.6 - seed * 9.0 - t * 0.25, t * 0.9 + seed * 3.0));
        float pulse = 0.22 * sin(t * 0.6 + seed * 2.3) + 0.12 * sin(t * 0.37 + seed * 6.1);

        light *= max(0.0, 1.0 + 0.9 * (wide - 0.5) + 0.4 * (fine - 0.5) + pulse);

        if (rise > 0.0) {
          float r = p.y / rise;
          light *= 1.0 - exp(-r * r);
        }

        return color / 255.0 * light;
      }

      // A beam that fades in at a random place, fades out, and comes back somewhere else.
      vec3 passingBeam(vec2 p, float index) {
        float clock = iTime / (8.0 + 7.0 * hash(vec2(index, 1.0))) + hash(vec2(index, 2.0));
        float fade = sin(fract(clock) * 3.14159265);
        vec2 id = vec2(index, floor(clock));
        float tint = hash(id + 0.5);
        vec3 color = tint > 0.8 ? vec3(20.0, 7.0, 6.0) : tint > 0.55 ? vec3(16.0, 13.0, 38.0) : vec3(6.0, 20.0, 58.0);

        return beam(
          p, mix(120.0, 1340.0, hash(id + 0.1)), mix(30.0, 70.0, hash(id + 0.3)), 0.02,
          color, mix(160.0, 400.0, hash(id + 0.4)), 2.0, 0.0, index + 20.0
        ) * fade * fade;
      }

      // Faint thin rays that fill the gaps between the beams.
      vec3 fillRays(vec2 p) {
        float t = iTime;
        float x0 = topEdgeX(p);
        float wide = noise(vec2(x0 / 48.0 + t * 0.1, t * 0.22));
        float fine = noise(vec2(x0 / 19.0 - t * 0.17, t * 0.35 + 7.0));
        float rays = 0.35 + 0.65 * (0.6 * wide + 0.4 * fine);
        float across = (x0 - 760.0) / 430.0;
        float reach = exp(-across * across) * exp(-pow(p.y / 340.0, 2.5));
        vec3 color = mix(vec3(4.0, 12.0, 34.0), vec3(13.0, 9.0, 28.0), noise(vec2(x0 / 210.0, 3.0)));

        return color / 255.0 * rays * reach;
      }

      void mainImage(out vec4 fragColor, in vec2 fragCoord) {
        vec2 p = toDesign(fragCoord);
        vec3 light = fillRays(p);

        light += beam(p, 752.0, 353.0, -0.05, vec3(0.0, 17.1, 78.9), 150.0, 2.5, 0.0, 1.0);
        light += beam(p, 222.5, 59.5, 0.016, vec3(6.2, 19.1, 55.1), 158.0, 1.46, 0.0, 2.0);
        light += beam(p, 471.0, 66.1, 0.02, vec3(16.3, 11.0, 25.2), 145.0, 2.83, 0.0, 3.0);
        light += beam(p, 434.6, 50.8, 0.043, vec3(15.8, 6.0, 5.8), 288.0, 5.15, 108.6, 4.0);
        light += beam(p, 666.3, 53.5, 0.008, vec3(8.2, 16.9, 42.7), 414.0, 4.35, 0.0, 5.0);
        light += beam(p, 666.3, 61.9, 0.026, vec3(24.9, 6.0, 0.0), 473.0, 6.0, 0.0, 6.0);
        light += beam(p, 884.8, 63.3, 0.048, vec3(5.0, 18.3, 46.1), 382.0, 4.25, 0.0, 7.0);
        light += beam(p, 885.8, 24.9, -0.026, vec3(21.6, 20.3, 17.9), 131.0, 1.15, 0.0, 8.0);
        light += beam(p, 913.7, 67.6, -0.033, vec3(2.7, 5.2, 24.1), 248.0, 2.44, 140.7, 9.0);
        light += beam(p, 1092.6, 81.2, -0.045, vec3(10.4, 5.3, 6.5), 306.0, 4.12, 0.0, 10.0);
        light += beam(p, 1333.0, 78.9, 0.082, vec3(8.5, 2.8, 0.0), 115.0, 1.7, 0.0, 11.0);

        for (int i = 0; i < 6; i++) {
          light += passingBeam(p, float(i));
        }

        light *= mix(1.0, 0.25, smoothstep(0.25, 1.0, abs(fragCoord.x / iResolution.x - 0.5) * 2.0));

        // The grain hides color bands in the dark gradients.
        float brightness = max(light.r, max(light.g, light.b));
        float grain = (hash(fragCoord) - 0.5) * (3.0 / 255.0) * smoothstep(0.0, 0.06, brightness);

        fragColor = vec4(vec3(14.0, 15.0, 18.0) / 255.0 + light + grain, 1.0);
      }
    `,
  },
];

const shadertoy = modifier((canvas, [source]) => {
  const gl = canvas.getContext("webgl");

  if (!gl) return;

  const fragment = `
    precision mediump float;
    uniform vec3 iResolution;
    uniform float iTime;
    ${source}
    void main() {
      mainImage(gl_FragColor, gl_FragCoord.xy);
    }
  `;
  const program = gl.createProgram();

  for (const [type, code] of [
    [gl.VERTEX_SHADER, "attribute vec2 p; void main() { gl_Position = vec4(p, 0.0, 1.0); }"],
    [gl.FRAGMENT_SHADER, fragment],
  ]) {
    const part = gl.createShader(type);

    gl.shaderSource(part, code);
    gl.compileShader(part);
    gl.attachShader(program, part);
  }

  gl.bindAttribLocation(program, 0, "p");
  gl.linkProgram(program);
  gl.useProgram(program);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0);
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);

  const resolution = gl.getUniformLocation(program, "iResolution");
  const time = gl.getUniformLocation(program, "iTime");
  const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
  let frame = 0;

  function draw(now) {
    if (canvas.width !== canvas.clientWidth) canvas.width = canvas.clientWidth;
    if (canvas.height !== canvas.clientHeight) canvas.height = canvas.clientHeight;
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.uniform3f(resolution, canvas.width, canvas.height, 1);
    gl.uniform1f(time, now / 1000);
    gl.drawArrays(gl.TRIANGLES, 0, 3);

    if (!still) frame = requestAnimationFrame(draw);
  }

  frame = requestAnimationFrame(draw);

  return () => cancelAnimationFrame(frame);
});
```

## Collections

- [21st.dev shaders](https://21st.dev/community/shaders): shader backgrounds from the community. They're written for React, but the GLSL in them works in any framework
- [Paper Shaders](https://shaders.paper.design/): fast shaders without dependencies, on npm as [`@paper-design/shaders`](https://github.com/paper-design/shaders) (Apache-2.0). The core package isn't tied to React
- [FreeFrontend background effects](https://freefrontend.com/javascript-background-effects/): background effects from CodePen, with WebGL, canvas, and CSS. Each one links to its pen, where the author sets the license
- [Shadertoy](https://www.shadertoy.com/): the largest gallery of fragment shaders, all with their source
- [GLSL Sandbox](https://glslsandbox.com/): another gallery of fragment shaders, which isn't accepting new ones at the moment

## Learn

- [The Book of Shaders](https://thebookofshaders.com/): a step-by-step guide to fragment shaders
- [WebGL Fundamentals](https://webglfundamentals.org/): how WebGL works, starting from the first triangle
- [Inigo Quilez's articles](https://iquilezles.org/articles/): noise, distance functions, and lighting. The code snippets are MIT, but the shader art needs a license

If you know of a good collection or guide, [open an issue](https://github.com/NullVoxPopuli/nvp.ui/issues), and we can add it here.
