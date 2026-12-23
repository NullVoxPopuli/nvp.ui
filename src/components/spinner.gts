import "./variables.css";
import "./spinner.css";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `role="progressbar"` element. It is named "Loading".
   * To name what is loading, set `aria-label` or `aria-labelledby`.
   */
  Element: HTMLSpanElement;
  Args: {
    /**
     * Default: `"medium"`.
     */
    size?: "small" | "medium" | "large";

    /**
     * Default: `"normal"`.
     */
    speed?: "slow" | "normal" | "fast";

    /**
     * The progress from 0 to 100. Without it, the ring shows no value.
     */
    progress?: number;
  };
}

function clamp(value: number): number {
  return Math.min(100, Math.max(0, value));
}

function isKnown(value: number | undefined): value is number {
  return typeof value === "number" && !Number.isNaN(value);
}

/**
 * `pathLength="100"` on the arc makes the dash length equal the percent.
 */
function dash(progress: number | undefined): string {
  if (!isKnown(progress)) return "25 75";

  const filled = clamp(progress);

  return `${filled} ${100 - filled}`;
}

function valueNow(progress: number | undefined): number | undefined {
  return isKnown(progress) ? Math.round(clamp(progress)) : undefined;
}

export const Spinner: TOC<Signature> = <template>
  {{! The svg is aria-hidden, so the progressbar has no semantic children. }}
  {{! template-lint-disable require-presentational-children }}
  <span
    class="nvp__spinner"
    role="progressbar"
    aria-label="Loading"
    aria-valuemin={{if (isKnown @progress) "0"}}
    aria-valuemax={{if (isKnown @progress) "100"}}
    aria-valuenow={{valueNow @progress}}
    data-size={{if @size @size "medium"}}
    data-speed={{if @speed @speed "normal"}}
    data-indeterminate={{if (isKnown @progress) false true}}
    ...attributes
  >
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <circle class="nvp__spinner__track" cx="12" cy="12" r="10" />
      <circle
        class="nvp__spinner__arc"
        cx="12"
        cy="12"
        r="10"
        pathLength="100"
        stroke-dasharray={{dash @progress}}
      />
    </svg>
  </span>
</template>;
