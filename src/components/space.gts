import "./variables.css";
import "./space.css";

import { registerDestructor } from "@ember/destroyable";

import Modifier from "ember-modifier";

import { startShader } from "./-private/space-shaders.ts";

import type { SpaceScene } from "./-private/space-shaders.ts";
import type { TOC } from "@ember/component/template-only";
import type Owner from "@ember/owner";
import type { ArgsFor } from "ember-modifier";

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
     * - nebula: glowing gas and dark dust in front of the stars
     * - warp: a jump through a hyperspace tunnel
     * - black-hole: a black hole with a hot gas disk, with the light bent by its gravity
     *
     * black-hole traces the path of light for each pixel,
     * so it costs the most GPU time. Keep it to one per page.
     */
    scene?: SpaceScene;

    /**
     * A multiplier for the speed of the animation. Default: `1`.
     */
    speed?: number;

    /**
     * For black-hole: the angle of the view above the disk, in degrees. Default: `10`.
     *
     * At `0`, the view is edge-on. At `90`, it looks down on the disk.
     * A negative angle looks from below.
     */
    tilt?: number;
  };
  Blocks: {
    /**
     * The content in front of the scene.
     */
    default: [];
  };
}

interface ShaderSignature {
  Element: HTMLCanvasElement;
  Args: {
    Named: {
      scene?: SpaceScene;
      speed?: number;
      tilt?: number;
    };
  };
}

/**
 * A new scene needs a new shader program.
 * A new speed or tilt only changes the inputs of the running one,
 * so a tilt slider can move without a pause.
 */
class Shader extends Modifier<ShaderSignature> {
  running?: ReturnType<typeof startShader>;
  scene?: SpaceScene;

  constructor(owner: Owner, args: ArgsFor<ShaderSignature>) {
    super(owner, args);
    registerDestructor(this, () => this.running?.stop());
  }

  modify(
    canvas: HTMLCanvasElement,
    _: [],
    { scene = "starfield", speed = 1, tilt = 10 }: ShaderSignature["Args"]["Named"],
  ) {
    if (this.running && this.scene === scene) {
      this.running.set({ speed, tilt });

      return;
    }

    this.running?.stop();
    this.scene = scene;
    this.running = startShader(canvas, {
      scene,
      speed,
      tilt,
      onState: (state) => {
        canvas.dataset.state = state;
      },
    });
  }
}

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
    <canvas
      class="nvp__space__canvas"
      aria-hidden="true"
      {{Shader scene=@scene speed=@speed tilt=@tilt}}
    ></canvas>
    <div class="nvp__space__content">{{yield}}</div>
  </div>
</template>;
