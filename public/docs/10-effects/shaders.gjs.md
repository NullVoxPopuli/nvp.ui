# Making shaders

[Space](/Docs/10-effects/space) has two scenes. There are many more shaders than that.
A shader is a small program that runs on the GPU and picks the color of each pixel.
This page shows how to draw your own, and where to find more.

## Your own shader

A fragment shader needs only a `<canvas>`, a WebGL context, and one triangle that covers the canvas.
Put the setup in a modifier, so it starts when the canvas renders and stops when it goes away.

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

Most shaders that you find on the web use the same inputs: the size of the canvas and the time.
To use one, paste its fragment shader into the string, and rename its inputs to match.
For example, Shadertoy calls them `iResolution` and `iTime`, and its entry point is `mainImage`.

Before you ship a shader, check these:

- Give the canvas `aria-hidden="true"`, and put text in the page, not in the shader
- Under `prefers-reduced-motion: reduce`, draw one frame and stop
- Stop the animation when the canvas is off screen. [Space](/Docs/10-effects/space) uses an `IntersectionObserver`
- Read the license of the shader. Many shaders on the web are free to view, but not free to use

## Collections

- [21st.dev shaders](https://21st.dev/community/shaders): shader backgrounds from the community, written for React. The GLSL in them works in any framework
- [Paper Shaders](https://shaders.paper.design/): fast shaders with no dependencies, from npm as [`@paper-design/shaders`](https://github.com/paper-design/shaders) (Apache-2.0). The core package is not tied to React
- [FreeFrontend background effects](https://freefrontend.com/javascript-background-effects/): background effects from CodePen, with WebGL, canvas, and CSS. Each one links to its pen, where the author sets the license
- [Shadertoy](https://www.shadertoy.com/): the largest gallery of fragment shaders, each with its source
- [GLSL Sandbox](https://glslsandbox.com/): a gallery of fragment shaders. You cannot add new ones at this time

## Learn

- [The Book of Shaders](https://thebookofshaders.com/): a step-by-step guide to fragment shaders
- [WebGL Fundamentals](https://webglfundamentals.org/): how WebGL works, from the first triangle
- [Inigo Quilez's articles](https://iquilezles.org/articles/): noise, distance functions, and lighting. The code snippets are MIT, but the shader art needs a license

Do you know a good collection or guide? [Open an issue](https://github.com/NullVoxPopuli/nvp.ui/issues) and we will add it here.
