import "./variables.css";
import "./space.css";

import { modifier } from "ember-modifier";

import { startShader } from "./-private/space-shaders.ts";

import type { SpaceScene } from "./-private/space-shaders.ts";
import type { TOC } from "@ember/component/template-only";

export interface SpaceSignature {
  /**
   * A block `<div>` that holds the canvas and the content.
   * Give it a size, for example a `min-height`.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The shader to draw. Default: `"starfield"`.
     *
     * - starfield: stars that slowly come closer
     * - nebula: gas clouds that drift in front of the stars
     * - warp: a flight down a tunnel of light
     * - black-hole: a disk of hot gas around a black hole, with the light bent by its gravity
     *
     * black-hole traces the path of light for each pixel,
     * so it costs the most GPU time. Keep it to one per page.
     */
    scene?: SpaceScene;

    /**
     * A multiplier for the speed of the animation. Default: `1`.
     */
    speed?: number;
  };
  Blocks: {
    /**
     * The content in front of the scene.
     */
    default: [];
  };
}

const shader = modifier(
  (canvas: HTMLCanvasElement, [scene, speed]: [SpaceScene | undefined, number | undefined]) => {
    return startShader(canvas, {
      scene: scene ?? "starfield",
      speed: speed ?? 1,
      onState: (state) => {
        canvas.dataset.state = state;
      },
    });
  },
);

/**
 * An animated space scene behind some content, drawn by a WebGL shader.
 *
 * The canvas is `aria-hidden`, so screen readers only see the content.
 *
 * The shader draws only while the canvas is on screen.
 * Under `prefers-reduced-motion: reduce`, it draws one still frame.
 * Without WebGL, a CSS gradient shows instead.
 */
export const Space: TOC<SpaceSignature> = <template>
  <div class="nvp__space" data-scene={{if @scene @scene "starfield"}} ...attributes>
    <canvas class="nvp__space__canvas" aria-hidden="true" {{shader @scene @speed}}></canvas>
    <div class="nvp__space__content">{{yield}}</div>
  </div>
</template>;
