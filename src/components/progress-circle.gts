import "./progress-circle.css";

import { Progress } from "ember-primitives/components/progress";

import type { TOC } from "@ember/component/template-only";

const r = 60;
const size = Math.PI * 2 * r;
const toOffset = (x: number) => ((100 - x) / 100) * size;

export interface Signature {
  /**
   * The `role="progressbar"` element.
   *
   * Give it a name with `aria-label` or `aria-labelledby`.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * How far along the progress is, from 0 to 100.
     * A value out of that range shows as 0 or 100.
     */
    value: number;
    /**
     * The CSS color of the filled part of the ring.
     */
    color: string;
  };
}

export const ProgressCircle: TOC<Signature> = <template>
  <Progress class="nvp_progress-circle" @value={{@value}} ...attributes as |x|>
    <x.Indicator class="nvp_progress" />
    <svg width="200" height="200" viewBox="0 0 200 200">
      <circle
        r={{r}}
        cx="100"
        cy="100"
        fill="transparent"
        stroke-dasharray={{size}}
        stroke-dashoffset="0"
      ></circle>
      <circle
        r={{r}}
        cx="100"
        cy="100"
        fill="transparent"
        {{! template-lint-disable no-inline-styles style-concatenation }}
        style="stroke: {{@color}}"
        stroke-linecap="round"
        stroke-dasharray={{size}}
        stroke-dashoffset="{{toOffset x.percent}}"
      ></circle>
    </svg>
  </Progress>
</template>;
