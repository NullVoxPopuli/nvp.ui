// eslint-disable-next-line @typescript-eslint/ban-ts-comment
// @ts-nocheck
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
  Element: HTMLElement;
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
    <svg width="200" height="200" viewPort="0 0 100 100">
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
    {{! template-lint-disable no-forbidden-elements }}
    <style>
      .nvp_progress-circle {
        .nvp_progress {
          height: 200px;
          width: 200px;
          position: absolute;
          text-align: center;
        }

        svg circle {
          transition: stroke-dashoffset 0.5s linear;
          stroke: #555;
          stroke-width: 1rem;
        }

        .nvp_progress:after {
          content: attr(data-percent) "%";
          line-height: 200px;
          font-size: 1.5rem;
        }
      }
    </style>
  </Progress>
</template>;
