import "../variables.css";
import "./styles.css";

import { registerDestructor } from "@ember/destroyable";

import Modifier from "ember-modifier";

import { startSpaceShader } from "./shaders.ts";

import type { SpaceScene } from "./shaders.ts";
import type { TOC } from "@ember/component/template-only";
import type Owner from "@ember/owner";
import type { ArgsFor } from "ember-modifier";

export interface SpaceSignature {
  /**
   * A `<div>` around the canvas and the content. Give it a height.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The scene. Default: `"starfield"`.
     *
     * - `"starfield"`: stars that slowly come closer
     * - `"nebula"`: glowing gas and dark dust in front of the stars
     */
    scene?: SpaceScene;

    /**
     * Multiplies the animation speed. Default: `1`.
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

interface ShaderSignature {
  Element: HTMLCanvasElement;
  Args: {
    Named: {
      scene?: SpaceScene;
      speed?: number;
    };
  };
}

/**
 * A new scene needs a new shader program.
 * A new speed only changes the clock of the running one,
 * so the scene does not jump or flash.
 */
class Shader extends Modifier<ShaderSignature> {
  running?: ReturnType<typeof startSpaceShader>;
  scene?: SpaceScene;

  constructor(owner: Owner, args: ArgsFor<ShaderSignature>) {
    super(owner, args);
    registerDestructor(this, () => this.running?.destroy());
  }

  modify(
    canvas: HTMLCanvasElement,
    _: [],
    { scene = "starfield", speed = 1 }: ShaderSignature["Args"]["Named"],
  ) {
    if (this.running && this.scene === scene) {
      this.running.set({ speed });

      return;
    }

    this.running?.stop();
    this.scene = scene;
    this.running = startSpaceShader(canvas, scene, {
      speed,
      onState: (state) => {
        canvas.dataset.state = state;
      },
    });
  }
}

/**
 * An animated space scene behind its content, drawn with WebGL.
 *
 * With `prefers-reduced-motion: reduce`, the scene does not move.
 * Without WebGL, a CSS gradient renders instead.
 */
export const Space: TOC<SpaceSignature> = <template>
  <div class="nvp__space" data-scene={{if @scene @scene "starfield"}} ...attributes>
    <canvas
      class="nvp__space__canvas"
      aria-hidden="true"
      {{Shader scene=@scene speed=@speed}}
    ></canvas>
    <div class="nvp__space__content">{{yield}}</div>
  </div>
</template>;
