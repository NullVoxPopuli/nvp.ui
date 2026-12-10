import "./variables.css";
import "./loading.css";

import { registerDestructor } from "@ember/destroyable";

import Modifier from "ember-modifier";

import { startLoadingShader } from "./-private/loading-shader.ts";

import type { TOC } from "@ember/component/template-only";
import type Owner from "@ember/owner";
import type { ArgsFor } from "ember-modifier";

export interface LoadingSignature {
  /**
   * The `role="status"` element.
   * Set `--loading-size` to change its size.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The text that a screen reader reads. Default: `"Loading"`.
     * It is not visible.
     */
    label?: string;

    /**
     * A multiplier for the speed of the animation. Default: `1`.
     */
    speed?: number;
  };
}

interface ShaderSignature {
  Element: HTMLCanvasElement;
  Args: {
    Named: {
      speed?: number;
    };
  };
}

class Shader extends Modifier<ShaderSignature> {
  running?: ReturnType<typeof startLoadingShader>;

  constructor(owner: Owner, args: ArgsFor<ShaderSignature>) {
    super(owner, args);
    registerDestructor(this, () => this.running?.stop());
  }

  modify(canvas: HTMLCanvasElement, _: [], { speed = 1 }: ShaderSignature["Args"]["Named"]) {
    if (this.running) {
      this.running.set({ speed });

      return;
    }

    this.running = startLoadingShader(canvas, {
      speed,
      onState: (state) => {
        canvas.dataset.state = state;
      },
    });
  }
}

/**
 * A loading indicator: a ring of glowing plasma, drawn by a WebGL shader.
 *
 * It is a `role="status"` region with a hidden label,
 * so a screen reader reads "Loading" when it shows.
 *
 * The shader draws only while the canvas is on screen.
 * Under `prefers-reduced-motion: reduce`, it draws one still frame.
 * Without WebGL, a CSS ring shows instead.
 */
export const Loading: TOC<LoadingSignature> = <template>
  <div class="nvp__loading" role="status" ...attributes>
    <canvas class="nvp__loading__canvas" aria-hidden="true" {{Shader speed=@speed}}></canvas>
    <span class="nvp__loading__label">{{if @label @label "Loading"}}</span>
  </div>
</template>;
