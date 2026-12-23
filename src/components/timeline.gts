import "./variables.css";
import "./timeline.css";

import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

const isString = (x: unknown) => typeof x === "string";

/**
 * An item takes `@indicator` and a default block,
 * or the `<:indicator>`, `<:summary>`, and `<:content>` blocks.
 */
export type ItemSignature =
  | {
      Element: HTMLDivElement;
      Args: {
        /**
         * The color of the dot.
         *
         * - `complete`: green
         * - `current`: the primary color, with a pulse ring
         * - `incomplete` (default): neutral
         */
        status?: "complete" | "current" | "incomplete";

        /**
         * The content of the dot, such as an emoji or an icon component.
         */
        indicator: string | ComponentLike;
      };
      Blocks: {
        /**
         * The summary.
         */
        default: [];
        indicator: never;
        summary: never;
        content: never;
      };
    }
  | {
      Element: HTMLDivElement;
      Args: {
        /**
         * The color of the dot.
         *
         * - `complete`: green
         * - `current`: the primary color, with a pulse ring
         * - `incomplete` (default): neutral
         */
        status?: "complete" | "current" | "incomplete";

        indicator?: undefined;
      };
      Blocks: {
        /**
         * The content of the dot. Without it, the dot is smaller and plain.
         */
        indicator: [];
        /**
         * The summary.
         */
        summary: [];
        /**
         * Details below the summary, such as a comment.
         */
        content: [];
        default: never;
      };
    };

const TimelineItem: TOC<ItemSignature> = <template>
  <div class="nvp__timeline__item" role="listitem" data-status={{@status}} ...attributes>
    <div class="nvp__timeline__indicator">
      <div class="nvp__timeline__dot" data-status={{@status}}>
        {{#if (or (has-block "indicator") @indicator)}}
          {{#if (isString @indicator)}}
            {{@indicator}}
          {{else if @indicator}}
            <@indicator />
          {{/if}}
          {{yield to="indicator"}}
        {{/if}}
      </div>
    </div>

    <div class="nvp__timeline__summary">
      {{yield to="summary"}}
      {{yield}}
    </div>

    {{#if (has-block "content")}}
      <div class="nvp__timeline__content">
        {{yield to="content"}}
      </div>
    {{/if}}
  </div>
</template>;

export interface TimelineSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Lays the items out from left to right, for example for a stepper.
     */
    horizontal?: boolean;
  };
  Blocks: {
    default: [typeof TimelineItem];
  };
}

/**
 * A list of events or steps, vertical or horizontal.
 *
 * @example
 * ```gts
 * import { Timeline } from "nvp.ui/timeline";
 *
 * <template>
 *   <Timeline as |Item|>
 *     <Item @status="complete" @indicator="✓">Merged the PR</Item>
 *     <Item @status="current" @indicator="→">Deploying to production</Item>
 *   </Timeline>
 * </template>
 * ```
 */
export const Timeline: TOC<TimelineSignature> = <template>
  <div class="nvp__timeline" data-horizontal={{if @horizontal "true"}} role="list" ...attributes>
    {{yield TimelineItem}}
  </div>
</template>;
