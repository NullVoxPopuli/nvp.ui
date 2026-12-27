/**
 * What the canvas does now. The components put it on `data-state`.
 *
 * - running: frames draw on each animation frame
 * - paused: the canvas is off screen, so no frames draw
 * - still: one frame, for `prefers-reduced-motion: reduce`
 * - unsupported: no WebGL, so the CSS fallback shows
 */

const VERTEX = `
attribute vec2 a_position;

void main() {
  gl_Position = vec4(a_position, 0.0, 1.0);
}
`;
function compile(gl, name, type, source) {
  const shader = gl.createShader(type);
  if (!shader) return null;
  gl.shaderSource(shader, source);
  gl.compileShader(shader);
  if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
    console.error(`nvp.ui ${name}: ${gl.getShaderInfoLog(shader) ?? "shader did not compile"}`);
    gl.deleteShader(shader);
    return null;
  }
  return shader;
}
function link(gl, source) {
  const vertex = compile(gl, source.name, gl.VERTEX_SHADER, VERTEX);
  const fragment = compile(gl, source.name, gl.FRAGMENT_SHADER, source.fragment);
  if (!vertex || !fragment) return null;
  const program = gl.createProgram();
  if (!program) return null;
  gl.attachShader(program, vertex);
  gl.attachShader(program, fragment);
  gl.linkProgram(program);
  gl.deleteShader(vertex);
  gl.deleteShader(fragment);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    console.error(`nvp.ui ${source.name}: ${gl.getProgramInfoLog(program) ?? "program did not link"}`);
    gl.deleteProgram(program);
    return null;
  }
  return program;
}

/**
 * Parses the color in a CSS variable
 * into 0 to 1 channels for a `vec3` uniform.
 */
function readColor(style, name, fallback) {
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
 * Draws with the context of the canvas until `stop()` runs.
 */
function run(canvas, source, options) {
  const transparent = source.transparent ?? false;
  const gl = canvas.getContext("webgl", {
    antialias: false,
    alpha: transparent
  });
  const program = gl ? link(gl, source) : null;
  if (!gl || !program) {
    options.onState("unsupported");
    return {
      gl,
      set() {},
      stop() {}
    };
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
  for (const [uniform, [variable, fallback]] of Object.entries(source.colors)) {
    gl.uniform3fv(gl.getUniformLocation(program, uniform), readColor(style, variable, fallback));
  }
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
  let speed = options.speed;
  const eased = new Set(source.eased);
  const targets = new Map();
  const floats = new Map();
  function setFloats(values, snap) {
    if (!values || !gl || !program) return;
    for (const [name, value] of Object.entries(values)) {
      let float = floats.get(name);
      if (!float) {
        float = {
          location: gl.getUniformLocation(program, name),
          value
        };
        floats.set(name, float);
      }
      targets.set(name, value);
      if (snap || !eased.has(name)) float.value = value;
    }
  }

  /**
   * About 95% of the way to the target in a third of a second.
   */
  function ease(seconds) {
    const step = 1 - Math.exp(-seconds / 0.1);
    for (const [name, float] of floats) {
      const target = targets.get(name) ?? float.value;
      float.value += (target - float.value) * step;
    }
  }
  setFloats(options.floats, true);
  let clock = source.stillTime;
  let last = null;
  let frame = 0;
  let visible = false;
  let lost = false;
  function draw(seconds) {
    if (!gl || lost) return;
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.uniform2f(resolution, canvas.width, canvas.height);
    gl.uniform1f(time, seconds);
    for (const float of floats.values()) {
      gl.uniform1f(float.location, float.value);
    }
    if (transparent) gl.clear(gl.COLOR_BUFFER_BIT);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }

  /**
   * The clock moves by the speed of each frame,
   * so a new speed does not make the scene jump.
   */
  function tick(now) {
    if (last !== null) {
      clock += (now - last) / 1000 * speed;
      ease((now - last) / 1000);
    }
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
      draw(source.stillTime);
      options.onState("still");
    } else if (visible) {
      frame = requestAnimationFrame(tick);
      options.onState("running");
    } else {
      options.onState("paused");
    }
  }
  function resize(width, height) {
    const ratio = Math.min(window.devicePixelRatio || 1, source.maxPixelRatio);
    canvas.width = Math.max(1, Math.round(width * ratio));
    canvas.height = Math.max(1, Math.round(height * ratio));

    /**
     * A new size clears the canvas, so a still frame draws again.
     */
    if (reducedMotion.matches) draw(source.stillTime);
  }
  const sizes = new ResizeObserver(entries => {
    for (const entry of entries) {
      resize(entry.contentRect.width, entry.contentRect.height);
    }
  });
  const onScreen = new IntersectionObserver(entries => {
    for (const entry of entries) {
      visible = entry.isIntersecting;
    }
    update();
  });

  /**
   * Browsers limit the number of WebGL contexts on a page,
   * and drop the oldest when there are too many.
   */
  function onLost(event) {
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
    gl,
    set(settings) {
      speed = settings.speed;
      setFloats(settings.floats, frame === 0);

      /**
       * A still frame does not redraw by itself.
       */
      if (reducedMotion.matches) draw(source.stillTime);
    },
    stop() {
      cancelAnimationFrame(frame);
      sizes.disconnect();
      onScreen.disconnect();
      reducedMotion.removeEventListener("change", update);
      canvas.removeEventListener("webglcontextlost", onLost);

      /**
       * The objects of a lost context are gone already.
       */
      if (lost) return;
      gl.deleteBuffer(buffer);
      gl.deleteProgram(program);
    }
  };
}

/**
 * Draws a fragment shader into the canvas until `stop()` or `destroy()` runs.
 *
 * - It draws only while the canvas is on screen
 * - It draws one still frame under `prefers-reduced-motion: reduce`
 * - It reads the CSS colors once, at the start
 * - `set()` changes the speed and the floats without a new shader
 * - It starts again when the browser gives back a lost context
 */
function startShader(canvas, source, options) {
  let speed = options.speed;
  const floats = Object.assign({}, options.floats);
  let shader = run(canvas, source, options);
  function onRestored() {
    shader.stop();
    shader = run(canvas, source, {
      speed,
      floats,
      onState: options.onState
    });
  }
  canvas.addEventListener("webglcontextrestored", onRestored);
  function stop() {
    canvas.removeEventListener("webglcontextrestored", onRestored);
    shader.stop();
  }
  return {
    set(settings) {
      speed = settings.speed;
      Object.assign(floats, settings.floats);
      shader.set(settings);
    },
    /**
     * Stops drawing, and keeps the context, so a new shader can draw on the same canvas.
     */
    stop,
    /**
     * Stops drawing, and gives the context back to the browser.
     * Browsers allow only a few WebGL contexts on a page,
     * and a page that adds and removes many canvases would run out.
     * The canvas cannot draw with WebGL after this.
     */
    destroy() {
      stop();
      shader.gl?.getExtension("WEBGL_lose_context")?.loseContext();
    }
  };
}

export { startShader };
//# sourceMappingURL=shader-canvas.js.map
