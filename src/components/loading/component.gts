import "../variables.css";
import "./styles.css";

import { registerDestructor } from "@ember/destroyable";

import Modifier, { modifier } from "ember-modifier";

import { loadingFloats, startLoadingShader } from "./shader.ts";

import type { TOC } from "@ember/component/template-only";
import type Owner from "@ember/owner";
import type { ArgsFor } from "ember-modifier";

export interface LoadingSignature {
  /**
   * A `role="status"` element, or a `role="progressbar"` element with `@progress`.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * The accessible name. It is not visible. Default: `"Loading"`.
     */
    label?: string;

    /**
     * The progress from 0 to 100. Without it, the ring spins.
     */
    progress?: number;

    /**
     * Multiplies the animation speed. Default: `1`.
     */
    speed?: number;
  };
}

interface ShaderSignature {
  Element: HTMLCanvasElement;
  Args: {
    Named: {
      progress?: number;
      speed?: number;
    };
  };
}

class Shader extends Modifier<ShaderSignature> {
  running?: ReturnType<typeof startLoadingShader>;

  constructor(owner: Owner, args: ArgsFor<ShaderSignature>) {
    super(owner, args);
    registerDestructor(this, () => this.running?.destroy());
  }

  modify(
    canvas: HTMLCanvasElement,
    _: [],
    { progress, speed = 1 }: ShaderSignature["Args"]["Named"],
  ) {
    const floats = loadingFloats(progress);

    if (this.running) {
      this.running.set({ speed, floats });

      return;
    }

    this.running = startLoadingShader(canvas, {
      speed,
      floats,
      onState: (state) => {
        canvas.dataset.state = state;
      },
    });
  }
}

function clamp(progress: number) {
  return Math.min(Math.max(progress, 0), 100);
}

function isProgress(progress: number | undefined): progress is number {
  return progress !== undefined;
}

/**
 * The CSS fallback draws the arc from this variable.
 */
const progressVariable = modifier((element: HTMLElement, [progress]: [number | undefined]) => {
  if (progress === undefined) {
    element.style.removeProperty("--loading-progress");
  } else {
    element.style.setProperty("--loading-progress", String(clamp(progress) / 100));
  }
});

/**
 * An animated loading ring, drawn with WebGL.
 *
 * With `prefers-reduced-motion: reduce`, the ring does not move.
 * Without WebGL, a CSS ring renders instead.
 */
export const Loading: TOC<LoadingSignature> = <template>
  <div
    class="nvp__loading"
    role={{if (isProgress @progress) "progressbar" "status"}}
    aria-label={{if (isProgress @progress) (if @label @label "Loading")}}
    aria-valuemin={{if (isProgress @progress) "0"}}
    aria-valuemax={{if (isProgress @progress) "100"}}
    aria-valuenow={{if (isProgress @progress) (clamp @progress)}}
    {{progressVariable @progress}}
    ...attributes
  >
    <canvas
      class="nvp__loading__canvas"
      aria-hidden="true"
      {{Shader progress=@progress speed=@speed}}
    ></canvas>
    {{#unless (isProgress @progress)}}
      <span class="nvp__loading__label">{{if @label @label "Loading"}}</span>
    {{/unless}}
  </div>
</template>;
