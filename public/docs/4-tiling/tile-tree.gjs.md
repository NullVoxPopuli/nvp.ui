# Tile Tree

A tiling window manager for the page.
Each [Tile](/Docs/4-tiling/tile) fills part of the container, and the tree divides the space between them.

- A new tile splits the tile that last had focus, along its longer side.
- Drag the gap between two tiles to resize them.
- Drag a title bar onto another tile to move the tile there. It lands on the side nearest to the pointer.
- Move tiles and focus with the [keyboard](#keyboard-shortcuts).
- Maximize a tile to cover the container. Restoring it, or opening a new tile, brings back the layout.

You own the list of tiles. `TileTree` renders its block once for each item in `@tiles`, and you remove the item in `@onClose`.

Tiles change size often, so make their content responsive.
Use a container query on your own wrapper (`container-type: inline-size`), not a viewport media query.

In this demo, the file tree has `@decorations={{false}}`. Drag the strip at its top to move it, and press Escape to close it.
To change the shader, edit `src/shaders/plasma.frag` in the editor.

```gjs live preview no-shadow
import { Aberration } from "nvp.ui/aberration";
import { Button } from "nvp.ui/button";
import { FileTree } from "nvp.ui/file-tree";
import { MenuButton } from "nvp.ui/menu-button";
import { Timeline } from "nvp.ui/timeline";
import { Tile, TileTree } from "nvp.ui/tile-tree";
import { trackedArray, trackedObject } from "@ember/reactive/collections";
import { tracked } from "@glimmer/tracking";
import { modifier } from "ember-modifier";

<template>
  <div class="tiles-demo" {{on "fullscreenchange" syncFullScreen}}>
    <div class="tiles-demo__bar">
      <MenuButton
        @actions={{KINDS}}
        @selected={{nextKind.value}}
        @onSelect={{pickKind}}
        @onClick={{openWindow}}
        @label="New window"
        @menuLabel="Choose the kind of window"
      />
      <Button @onClick={{reset}}>Reset</Button>
      <Button @onClick={{toggleFullScreen}}>
        {{if isFullScreen.value "Exit full screen" "Full screen"}}
      </Button>
    </div>

    <TileTree
      @tiles={{windows}}
      @storageKey="nvp.ui/tile-tree-demo/layout"
      class="tiles-demo__tiles"
      as |item|
    >
      {{#let (kindOf item) as |kind|}}
        <Tile
          @title={{kind.title}}
          @decorations={{kind.decorations}}
          @onClose={{fn closeWindow item}}
        >
          <kind.Body />
        </Tile>
      {{/let}}
    </TileTree>
  </div>

  <style>
    .tiles-demo {
      display: flex;
      flex-direction: column;
      gap: var(--gap-2);
      height: 36rem;
    }

    .tiles-demo:fullscreen {
      box-sizing: border-box;
      height: 100%;
      padding: var(--padding-2);
      background: var(--color-page-background);
    }

    .tiles-demo__bar {
      display: flex;
      gap: var(--gap-2);
    }

    .tiles-demo__tiles {
      flex: 1 1 auto;
      border: var(--border-width) var(--border-style) var(--border-color);
      border-radius: var(--radius);
    }

    .tiles-demo .nvp__window__body:has(> .tiles-demo__fill) {
      padding: 0;
      overflow: hidden;
    }

    .tiles-demo__fill {
      box-sizing: border-box;
      height: 100%;
      margin: 0;
    }

    .tiles-demo__fill .nvp__file-tree {
      height: 100%;
    }

    .tiles-demo__editor {
      display: flex;
      flex-direction: column;
    }

    .tiles-demo__editor header {
      padding: var(--padding-1) var(--padding-2);
      border-bottom: var(--border-width) var(--border-style) var(--border-color);
      font-family: ui-monospace, monospace;
      font-size: 0.75rem;
    }

    .tiles-demo__editor textarea {
      flex: 1 1 auto;
      padding: var(--padding-2);
      border: 0;
      background: transparent;
      color: inherit;
      font-family: ui-monospace, monospace;
      font-size: 0.8125rem;
      resize: none;
    }

    .tiles-demo__shader {
      position: relative;
    }

    .tiles-demo__shader canvas {
      display: block;
      width: 100%;
      height: 100%;
    }

    .tiles-demo__shader output {
      position: absolute;
      inset: auto 0 0;
      max-height: 50%;
      overflow: auto;
      padding: var(--padding-2);
      background: color-mix(in oklab, black 80%, transparent);
      color: #ffb4b4;
      font-family: ui-monospace, monospace;
      font-size: 0.75rem;
      white-space: pre-wrap;
    }

    .tiles-demo__shader output:empty {
      display: none;
    }

    .tiles-demo__image {
      position: relative;
    }

    .tiles-demo__time {
      font-size: 0.75rem;
      opacity: 0.7;
    }

    .tiles-demo__image svg {
      display: block;
      width: 100%;
      height: 100%;
    }

    .tiles-demo__image figcaption {
      position: absolute;
      inset: auto auto var(--padding-2) var(--padding-2);
      color: white;
      font-family: ui-monospace, monospace;
    }
  </style>
</template>

const FilesBody = <template>
  <div class="tiles-demo__fill">
    <FileTree
      @label="Project"
      @files={{files}}
      @current={{current.value}}
      @newFileName="notes.md"
      @onOpen={{openFile}}
      @onAdd={{addFile}}
      @onRemove={{removeFile}}
    />
  </div>
</template>;

const EditorBody = <template>
  <div class="tiles-demo__fill tiles-demo__editor">
    {{#if current.value}}
      <header>{{current.value}}</header>
      <textarea
        aria-label="Text of {{current.value}}"
        spellcheck="false"
        value={{textOf current.value}}
        {{on "input" saveText}}
      ></textarea>
    {{else}}
      <p>Open a file in Files.</p>
    {{/if}}
  </div>
</template>;

const ShaderBody = <template>
  <div class="tiles-demo__fill tiles-demo__shader">
    <canvas role="img" aria-label="Colors from {{SHADER_PATH}}" {{shader (shaderSource)}}></canvas>
    <output></output>
  </div>
</template>;

const ImageBody = <template>
  <figure class="tiles-demo__fill tiles-demo__image">
    <svg
      viewBox="0 0 160 90"
      preserveAspectRatio="xMidYMid slice"
      role="img"
      aria-label="Mountains at sunset"
    >
      <defs>
        <linearGradient id="tiles-demo-sky" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stop-color="#2b1055" />
          <stop offset="0.6" stop-color="#d53369" />
          <stop offset="1" stop-color="#ffb26b" />
        </linearGradient>
      </defs>
      <rect width="160" height="90" fill="url(#tiles-demo-sky)" />
      <circle cx="112" cy="58" r="14" fill="#ffe29a" />
      <path d="M0 90 L0 62 L28 40 L50 58 L76 30 L104 60 L126 48 L160 70 L160 90 Z" fill="#3a1c4a" />
      <path d="M0 90 L0 74 L36 60 L64 76 L96 62 L130 78 L160 70 L160 90 Z" fill="#1e0f2e" />
    </svg>
    <figcaption><Aberration>sunset.svg</Aberration></figcaption>
  </figure>
</template>;

const ActivityBody = <template>
  {{#if activity.length}}
    <Timeline as |Item|>
      {{#each activity as |entry index|}}
        <Item @status={{if (eq index 0) "current" "complete"}} @indicator={{entry.icon}}>
          {{entry.text}}
          <div class="tiles-demo__time">{{entry.time}}</div>
        </Item>
      {{/each}}
    </Timeline>
  {{else}}
    <p>Nothing happened yet. Open a file, or a new window.</p>
  {{/if}}
</template>;

const KINDS = [
  { id: "files", title: "Files", label: "New file tree", Body: FilesBody, decorations: false },
  { id: "editor", title: "Editor", label: "New editor", Body: EditorBody },
  { id: "shader", title: "Shader", label: "New shader", Body: ShaderBody },
  { id: "image", title: "Image", label: "New image", Body: ImageBody },
  { id: "activity", title: "Activity", label: "New activity log", Body: ActivityBody },
];

const SHADER_PATH = "src/shaders/plasma.frag";

const PLASMA = `precision mediump float;

uniform vec2 resolution;
uniform float time;

void main() {
  vec2 p = (gl_FragCoord.xy * 2.0 - resolution) / min(resolution.x, resolution.y);
  float v = sin(p.x * 3.0 + time)
    + sin(p.y * 3.0 + time * 1.3)
    + sin((p.x + p.y) * 2.0 + time * 0.7)
    + sin(length(p) * 4.0 - time * 1.7);

  gl_FragColor = vec4(0.5 + 0.5 * cos(v + vec3(0.0, 2.0, 4.0)), 1.0);
}
`;

const STARTING_FILES = {
  "README.md": "# Tiles\n\nDrag a title bar onto another tile to move its window.\n",
  "src/app.gjs": "<template>\n  <h1>Hello</h1>\n</template>\n",
  [SHADER_PATH]: PLASMA,
};

const STARTING_WINDOWS = ["files", "editor", "shader", "image"];

const saved = load();
const windows = trackedArray(saved.windows ?? STARTING_WINDOWS.map((kind) => ({ kind })));
const files = trackedArray(saved.files ?? Object.keys(STARTING_FILES));
const contents = trackedObject(saved.contents ?? { ...STARTING_FILES });
const current = tracked(saved.current ?? SHADER_PATH);
const nextKind = tracked("shader");
const activity = trackedArray([]);
const isFullScreen = tracked(false);

function kindOf(item) {
  return KINDS.find((kind) => kind.id === item.kind) ?? KINDS[0];
}

function pickKind(action) {
  nextKind.value = action.id;
}

function openWindow() {
  windows.push({ kind: nextKind.value });
  log("+", `Opened a new ${kindOf({ kind: nextKind.value }).title} window`);
  store();
}

function closeWindow(item) {
  windows.splice(windows.indexOf(item), 1);
  log("×", `Closed ${kindOf(item).title}`);
  store();
}

function reset() {
  windows.splice(0, windows.length);
  for (const kind of STARTING_WINDOWS) windows.push({ kind });
  log("↺", "Reset the windows");
  store();
}

function openFile(path) {
  current.value = path;
  log("▸", `Opened ${path}`);
  store();
}

function addFile(name) {
  if (!name) return "Type a name";
  if (files.includes(name)) return `${name} is already in the project`;

  files.push(name);
  contents[name] = "";
  openFile(name);
}

function removeFile(path) {
  files.splice(files.indexOf(path), 1);
  delete contents[path];
  if (current.value === path) current.value = files[0];
  log("−", `Deleted ${path}`);
  store();
}

function textOf(path) {
  return contents[path] ?? "";
}

function saveText(event) {
  contents[current.value] = event.target.value;
  store();
}

function shaderSource() {
  return contents[SHADER_PATH] ?? PLASMA;
}

function log(icon, text) {
  activity.unshift({ icon, text, time: new Date().toLocaleTimeString() });
  if (activity.length > 8) activity.pop();
}

function syncFullScreen(event) {
  isFullScreen.value = document.fullscreenElement === event.currentTarget;
}

function toggleFullScreen(event) {
  if (document.fullscreenElement) {
    document.exitFullscreen();
  } else {
    event.currentTarget.closest(".tiles-demo").requestFullscreen();
  }
}

/**
 * Draws the fragment shader on the canvas, again each frame.
 * An edit of the file compiles it again. A compile error shows in the `<output>`.
 */
const shader = modifier((canvas, [source]) => {
  const error = canvas.nextElementSibling;
  const gl = canvas.getContext("webgl");

  if (!gl) {
    error.textContent = "This browser has no WebGL.";
    return;
  }

  let program;

  try {
    program = link(gl, source);
    error.textContent = "";
  } catch (problem) {
    error.textContent = problem.message;
    return;
  }

  const buffer = gl.createBuffer();

  gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  gl.useProgram(program);

  const position = gl.getAttribLocation(program, "position");
  const resolution = gl.getUniformLocation(program, "resolution");
  const time = gl.getUniformLocation(program, "time");
  const still = matchMedia("(prefers-reduced-motion: reduce)").matches;

  gl.enableVertexAttribArray(position);
  gl.vertexAttribPointer(position, 2, gl.FLOAT, false, 0, 0);

  let frame = requestAnimationFrame(function draw(now) {
    const width = Math.round(canvas.clientWidth * devicePixelRatio);
    const height = Math.round(canvas.clientHeight * devicePixelRatio);

    if (canvas.width !== width || canvas.height !== height) {
      canvas.width = width;
      canvas.height = height;
    }

    gl.viewport(0, 0, width, height);
    gl.uniform2f(resolution, width, height);
    gl.uniform1f(time, still ? 0 : now / 1000);
    gl.drawArrays(gl.TRIANGLES, 0, 3);

    frame = requestAnimationFrame(draw);
  });

  return () => {
    cancelAnimationFrame(frame);
    gl.deleteProgram(program);
    gl.deleteBuffer(buffer);
  };
});

function compile(gl, type, source) {
  const compiled = gl.createShader(type);

  gl.shaderSource(compiled, source);
  gl.compileShader(compiled);

  if (!gl.getShaderParameter(compiled, gl.COMPILE_STATUS)) {
    const message = gl.getShaderInfoLog(compiled);

    gl.deleteShader(compiled);
    throw new Error(message);
  }

  return compiled;
}

function link(gl, source) {
  const program = gl.createProgram();

  gl.attachShader(
    program,
    compile(
      gl,
      gl.VERTEX_SHADER,
      "attribute vec2 position; void main() { gl_Position = vec4(position, 0.0, 1.0); }",
    ),
  );
  gl.attachShader(program, compile(gl, gl.FRAGMENT_SHADER, source));
  gl.linkProgram(program);

  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    throw new Error(gl.getProgramInfoLog(program));
  }

  return program;
}

/**
 * Keeps the windows and the files after a reload. The container keeps only the layout.
 */
function load() {
  try {
    return JSON.parse(localStorage.getItem("nvp.ui/tile-tree-demo") ?? "null") ?? {};
  } catch {
    return {};
  }
}

function store() {
  try {
    localStorage.setItem(
      "nvp.ui/tile-tree-demo",
      JSON.stringify({
        windows: Array.from(windows),
        files: Array.from(files),
        contents: { ...contents },
        current: current.value,
      }),
    );
  } catch {
    /* Private windows can block storage. The demo still works. */
  }
}
```

## App layout

[Open the app layout demo](/demos/tile-tree/app-layout), a full-screen mail app.

Each part of the app is a tile, and adapts to the size of the tile with container queries.
For example, the navigation is a rail in a narrow tile, a sidebar in a wider one, and a top bar in a short, wide one.
The buttons at the top switch between four layouts.

## Ask for a size

By default, a new split divides the space equally.
Set `@size` on a `Tile` to ask for a percentage of the split. The other half gets the rest.
The size applies when the tile opens, and when it moves to another tile.

Here, the file list opens at 25%.

```gjs live preview no-shadow
import { Button } from "nvp.ui/button";
import { Tile, TileTree } from "nvp.ui/tile-tree";
import { trackedArray } from "@ember/reactive/collections";

<template>
  <Button @onClick={{toggleFiles}}>Toggle files</Button>

  <TileTree @tiles={{windows}} class="size-demo" as |item|>
    <Tile @title={{item}} @size={{sizeOf item}}>{{item}}</Tile>
  </TileTree>

  <style>
    .size-demo {
      height: 14rem;
      margin-block-start: var(--gap-2);
    }
  </style>
</template>

const windows = trackedArray(["Editor", "Files"]);

const sizeOf = (item) => (item === "Files" ? 25 : undefined);

function toggleFiles() {
  const index = windows.indexOf("Files");

  if (index === -1) windows.push("Files");
  else windows.splice(index, 1);
}
```

## Keep a minimum size

Set `@minWidth` or `@minHeight` on a `Tile`, in pixels.
The minimum applies when the user drags a handle and when the container shrinks.
The container cannot shrink below the total that its tiles need.
Without a minimum, a tile keeps at least 10% of its split.

Here, the player stays at least 160px tall. Drag the handle between the tiles.

```gjs live preview no-shadow
import { Tile, TileTree } from "nvp.ui/tile-tree";

<template>
  <TileTree @tiles={{windows}} @defaultLayout={{layout}} class="min-size-demo" as |item|>
    <Tile @title={{item}} @minHeight={{minHeightOf item}}>{{item}}</Tile>
  </TileTree>

  <style>
    .min-size-demo {
      height: 20rem;
    }
  </style>
</template>

const windows = ["Player", "Queue"];

const layout = { orientation: "vertical", sizes: [50, 50], first: 0, second: 1 };

const minHeightOf = (item) => (item === "Player" ? "160px" : undefined);
```

## Keyboard shortcuts

Add `{{windowShortcuts tile}}` to each `Tile`. The block yields `tile` after the item.
With focus in a tile, hold <kbd>Alt</kbd> (<kbd>⌥</kbd> Option on a Mac) and press:

- <kbd>I</kbd>, <kbd>J</kbd>, <kbd>K</kbd>, or <kbd>L</kbd> to move focus up, left, down, or right.
- <kbd>Shift</kbd> with one of those keys to move the tile.
- <kbd>R</kbd> to rotate the split that the tile is in.

The direction keys go by position, so on Dvorak they are <kbd>C</kbd>, <kbd>H</kbd>, <kbd>T</kbd>, and <kbd>N</kbd>.
<kbd>R</kbd> goes by letter. If a layout has <kbd>R</kbd> in one of the four direction positions, it moves focus instead.

`WindowShortcutHints` lists the shortcuts with the letters of the user's keyboard layout.
Not every browser exposes the layout, so the letters can change after the first key press. They are saved in `localStorage`.

```gjs live preview no-shadow
import { Tile, TileTree, WindowShortcutHints, windowShortcuts } from "nvp.ui/tile-tree";

<template>
  <WindowShortcutHints aria-label="Window shortcuts" />

  <TileTree @tiles={{WINDOWS}} class="keys-demo" as |item tile|>
    <Tile @title={{item}} {{windowShortcuts tile}}>
      <textarea
        aria-label="Notes in {{item}}"
        placeholder="Focus here, then use the keys"
      ></textarea>
    </Tile>
  </TileTree>

  <style>
    .keys-demo {
      height: 18rem;
      margin-block-start: var(--gap-2);
    }

    .keys-demo textarea {
      display: block;
      box-sizing: border-box;
      width: 100%;
      height: 100%;
      resize: none;
    }
  </style>
</template>

const WINDOWS = ["One", "Two", "Three"];
```

To use other keys, call the methods of `tile`. A direction is `"left"`, `"right"`, `"up"`, or `"down"`.

- `tile.focus(direction)` moves focus to the next tile in that direction.
- `tile.move(direction)` moves the tile past the next tile in that direction. If there is none, the tile takes that whole side of the container.
- `tile.rotate()` rotates the split a quarter turn clockwise.

## Keep the layout after a reload

Set `@storageKey` to save the layout in `localStorage` under that key.

```hbs
<TileTree @tiles={{windows}} @storageKey="my-app/tiles" as |item|>
```

The layout refers to each tile by its index in `@tiles`, so save the list too, and restore it in the same order.

- The layout is read once, on the first render.
- A tile that is not in the layout opens as a new tile.
- A layout that cannot be read, such as one from an older version, is ignored.

## Start from a layout

`@defaultLayout` applies when there is no saved layout.
It has the same format as the saved one, so you can arrange the tiles by hand and copy the layout from `localStorage`.

```gjs
import { Tile, TileTree } from "nvp.ui/tile-tree";

const windows = ["Now Playing", "Preview", "Live"];

/**
 * Now Playing across the top, Preview and Live side by side below it.
 */
const defaultLayout = {
  orientation: "vertical",
  sizes: [25, 75],
  first: 0,
  second: { orientation: "horizontal", sizes: [50, 50], first: 1, second: 2 },
};

<template>
  <TileTree
    @tiles={{windows}}
    @storageKey="my-app/tiles"
    @defaultLayout={{defaultLayout}}
    as |item|
  >
    <Tile @title={{item}}>{{item}}</Tile>
  </TileTree>
</template>
```

- `first` and `second` are each an index in `@tiles`, or another split.
- `horizontal` puts the halves side by side, and `vertical` stacks them.
- `sizes` are percentages.
- A tile that is not in the layout opens as a new tile.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- Each [Tile](/Docs/4-tiling/tile#accessibility) is a region.
- The gap between two tiles is a window splitter (`role="separator"`). The arrow keys resize the tiles, and Home and End move the splitter to its limits.
- `@resizeLabel` is the accessible name of the splitters. Default: "Resize windows".
- Without `windowShortcuts`, only a pointer can move a tile.
- The tiles under a maximized tile are hidden from keyboard focus and screen readers.
- `WindowShortcutHints` is a `<dl>`. Name it with `aria-label` or `aria-labelledby`.
- With `prefers-reduced-motion: reduce`, tiles move without animation.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/tile-tree"
    @name="TileTreeSignature"
  />
</template>
```

### WindowLayout

```gjs live preview no-shadow
import { APIDocs } from "kolay";

<template>
  <APIDocs @package="." @module="declarations/components/tile-tree/tree" @name="WindowLayout" />
</template>
```

### State Attributes

|        key         | element                 | description                                |
| :----------------: | :---------------------- | :----------------------------------------- |
|  `[data-moving]`   | `.nvp__tile-tree`       | present while tiles animate                |
|  `[data-moving]`   | `.nvp__tile-tree__slot` | the tile that animates above the others    |
|   `[data-zone]`    | `.nvp__tile-tree__drop` | the side of the target that the tile takes |
| `[data-maximized]` | `.nvp__tile-tree`       | present while a tile is maximized          |
| `[data-maximized]` | `.nvp__tile-tree__tile` | the maximized tile                         |

### CSS Variables

|          variable          | description                                            |
| :------------------------: | :----------------------------------------------------- |
|     `--tile-tree-gap`      | the gap around and between the tiles. Default `0.5rem` |
| `--tile-tree-handle-color` | the line in a gap on hover and focus                   |
|  `--tile-tree-drop-color`  | the preview of where a dragged tile lands              |

### WindowShortcutHints

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/tile-tree/shortcut-hints"
    @name="WindowShortcutHintsSignature"
  />
</template>
```
