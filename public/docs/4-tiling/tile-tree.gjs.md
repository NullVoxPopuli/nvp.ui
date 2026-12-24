# Tile Tree

Tiles the windows within it, like a tiling window manager does. Each [Tile](/Docs/4-tiling/tile) fills a tile of the tree, and together they fill the container.

- A new window splits the window with the focus, along its longer side.
- Drag the gap between two tiles to resize them.
- Drag a title bar onto another tile to move the window there. It'll take whichever side of that tile is closest to the pointer.
- Windows and the focus can also be moved with the keyboard. See [Keyboard shortcuts](#keyboard-shortcuts).
- When a window closes, the other half of its split takes the space.
- The maximize button makes a window cover the container, and the restore button puts it back. The tiles underneath keep their places, and opening a new window un-maximizes.
- Windows slide and grow to their new tiles after each change, and a maximized window grows from (and shrinks back to) its tile.

You own the list of windows. The container renders its block once for each item, and it's up to you to remove an item in `@onClose`.

The content of each window should be fully responsive, because windows change size whenever other windows open, close, or move, and the content is laid out again on each frame of that animation.
Use sizes that follow the window, like percent, flex, and grid, rather than fixed widths. If the layout needs to change at a certain width, use a container query on your own wrapper with `container-type: inline-size`, rather than a viewport media query.

Any component can go in a window. This demo has a file tree, an editor, a WebGL shader, an image, and an activity log -- editing `src/shaders/plasma.frag` in the editor changes the shader.

The file tree has `@decorations={{false}}`, so it doesn't have a title bar. To move it, drag the strip at its top, and to close it, press Escape.

The windows, files, and layout are all kept after a reload, and "Full screen" gives the tiles the whole screen.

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

[Open the app layout demo](/demos/tile-tree/app-layout). It needs the whole screen.

The demo is a mail app, where each part of it is a window: the navigation, the message list, the message, the contact, and a weekly report.

Each window uses container queries to lay out its content based on the size of its own tile, rather than the size of the screen. So the navigation is a rail in a narrow tile, a sidebar in a wider one, and a top bar in a short, wide one, and the message list shows more columns as its tile gets wider.

Each click on an icon in the navigation opens another window: a message list, a contact, the weekly report, or a new draft.
Message lists have their own filters, which add up, so you can open two lists to see two sets of filters side by side.
Messages open in their own window next to the other messages from the same list, so you can have as many open as you want.

The buttons at the top switch between four layouts, and from there you can drag, resize, and close the windows to make your own.

## Ask for a size

By default, both halves of a new split are the same size. To ask for something different, give a `Tile` a `@size`, in percent, and the other half gets the rest.

This applies when a window opens, and when it's dragged to another tile.

In this demo, the file list asks for 25% each time it opens.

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

Give a `Tile` a `@minWidth` or `@minHeight` in pixels, such as `@minHeight="160px"`.
The tile keeps at least that size when a handle moves or the container shrinks, and the other tiles give up the space instead. The container won't get smaller than what its tiles need, so at that point the page scrolls.

Tiles without a minimum keep 10% of their split.

In this demo, the player keeps a height of 160px. Try dragging the handle between the tiles.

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

Put `{{windowShortcuts tile}}` on each `Tile`, using the `tile` that the block yields after the item.
Then, while the focus is in a window, hold <kbd>Alt</kbd> (<kbd>⌥</kbd> Option on a Mac):

- The keys where <kbd>I</kbd>, <kbd>J</kbd>, <kbd>K</kbd>, and <kbd>L</kbd> are on a QWERTY keyboard move the focus to the next window in that direction. On Dvorak, those are <kbd>C</kbd>, <kbd>H</kbd>, <kbd>T</kbd>, and <kbd>N</kbd>.
- Adding <kbd>Shift</kbd> moves the window instead.
- <kbd>R</kbd> rotates the split of the window.

The shortcuts use Alt instead of Super, because a lot of operating systems already use Super for moving their own windows.

`WindowShortcutHints` lists these keys, using the letters of the user's keyboard layout.
Some browsers tell the page what the layout is up front, and others only reveal the letter of each key as it's pressed, so the hints may change after the first key press. The letters are kept in `localStorage` for the next visit.

<details>
<summary>Why the direction keys go by place, and R goes by letter</summary>

The four direction keys make a shape under your hand, just like the arrow keys. The shape is what you remember, so `windowShortcuts` reads `event.code`, which is the _place_ of a key. On every layout, the shape stays the same, and only the letters on it change.

<kbd>R</kbd> is for "rotate", so there, the letter is what you remember, and `windowShortcuts` reads `event.key`, which is the letter that the key types. On Dvorak, <kbd>R</kbd> is where <kbd>O</kbd> is on QWERTY.
On a Mac, Option changes the character that a key types, so the letter comes from what `WindowShortcutHints` learned about the layout.

Places win over letters. If a layout has <kbd>R</kbd> in one of the four places, that key moves the focus, so if you add your own letter shortcuts, pick letters that aren't in those places on common layouts.

</details>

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

For other keys, you can call the `tile` yourself. A direction is `"left"`, `"right"`, `"up"`, or `"down"`.

- `tile.focus(direction)` puts the focus in the window of the next tile in that direction.
- `tile.move(direction)` moves the window past the next tile in that direction, like dragging does. If there isn't a tile there, the window takes that whole side of the container.
- `tile.rotate()` turns the split of the window a quarter turn clockwise.

## Keep the layout after a reload

Give `@storageKey` a name, and the container saves the tiles and their sizes in `localStorage` under that name after each change.

```hbs
<TileTree @tiles={{windows}} @storageKey="my-app/tiles" as |item|>
```

The layout only knows a window by its index in `@tiles`, so you need to save the list of windows yourself, in the same order, like the demo does.

- The layout is read once, on the first render.
- If an item's index isn't in the layout, it splits a tile, like a new window does.
- Layouts that can't be read, such as ones from an older version, are ignored.

## Start from a layout

`@defaultLayout` is used when there isn't a saved layout yet, like on the first visit.
It has the same shape as what `@storageKey` saves, so you can arrange the windows by hand, copy the layout out of `localStorage`, and use that as the default.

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

- A window is its index in `@tiles`.
- A split has an orientation, and the sizes of its two halves in percent. `horizontal` puts the halves side by side, and `vertical` stacks them.
- A saved layout wins over `@defaultLayout`.
- Windows that the layout doesn't place split a tile, like a new window does.

## Installation

```bash
pnpm add nvp.ui
```

## Accessibility

- Each [Tile](/Docs/4-tiling/tile) is a region of the page. How the focus and keys work within one is covered on its page.
- The gaps between tiles are window splitters (`role="separator"`). When one has the focus, the arrow keys resize the tiles, and Home and End move the gap to its limits.
- `@resizeLabel` is the accessible name of the gaps, "Resize windows" by default.
- Windows can be dragged to another tile with a pointer, or moved there with the keyboard, via `windowShortcuts`. See [Keyboard shortcuts](#keyboard-shortcuts).
- The tiles under a maximized window have `visibility: hidden`, so the focus and screen readers skip them.
- `WindowShortcutHints` is a `<dl>`. Give it a name with `aria-label` or `aria-labelledby`.
- With `prefers-reduced-motion: reduce`, windows go straight to their new tiles without animating.

## API Reference

```gjs live preview no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="."
    @module="declarations/components/tile-tree/component"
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
|  `[data-moving]`   | `.nvp__tile-tree`       | the windows slide to their new tiles now   |
|  `[data-moving]`   | `.nvp__tile-tree__slot` | the window that flies on top during a move |
|   `[data-zone]`    | `.nvp__tile-tree__drop` | the side of the tile that the window takes |
| `[data-maximized]` | `.nvp__tile-tree`       | a window covers the container now          |
| `[data-maximized]` | `.nvp__tile-tree__tile` | the tile of the window that covers it      |

### CSS Variables

|          variable          | description                                            |
| :------------------------: | :----------------------------------------------------- |
|     `--tile-tree-gap`      | the gap around and between the tiles. Default `0.5rem` |
| `--tile-tree-handle-color` | the line in a gap under the pointer, or with the focus |
|  `--tile-tree-drop-color`  | the preview of where a moved window goes               |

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
