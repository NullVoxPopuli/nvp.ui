import "./variables.css";
import "./loading.css";

import { registerDestructor } from "@ember/destroyable";

import Modifier, { modifier } from "ember-modifier";

import { loadingFloats, startLoadingShader } from "./-private/loading-shader.ts";

import type { TOC } from "@ember/component/template-only";
import type Owner from "@ember/owner";
import type { ArgsFor } from "ember-modifier";

export interface LoadingSignature {
  /**
   * The `role="status"` element,
   * or the `role="progressbar"` element when `@progress` is set.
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
     * How far along the work is, from 0 to 100.
     * When it is set, the ring does not spin,
     * and an arc fills to the value.
     * A value out of that range shows as 0 or 100.
     */
    progress?: number;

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
      progress?: number;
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
 * A loading indicator: a ring of glowing plasma, drawn by a WebGL shader.
 *
 * It is a `role="status"` region with a hidden label,
 * so a screen reader reads "Loading" when it shows.
 * With `@progress`, it is a `role="progressbar"` with the label as its name.
 *
 * The shader draws only while the canvas is on screen.
 * Under `prefers-reduced-motion: reduce`, it draws one still frame.
 * Without WebGL, a CSS ring shows instead.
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
