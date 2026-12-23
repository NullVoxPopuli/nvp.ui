import "./variables.css";
import "./badge.css";

import { Button } from "./button.gts";

import type { Signature as ButtonSignature } from "./button.gts";
import type { TOC } from "@ember/component/template-only";
import type { ComponentLike } from "@glint/template";

export interface BadgeSignature {
  Element: HTMLSpanElement;
  Args: {
    /**
     * The color of the badge.
     */
    variant?: "danger" | "primary" | "secondary" | "default" | undefined;

    /**
     * Text or an emoji before the content. For an icon, use the `<:start>` block, not both.
     */
    start?: string;

    /**
     * Text or an emoji after the content. For an icon, use the `<:end>` block, not both.
     */
    end?: string;
  };
  Blocks: {
    /**
     * The text of the badge.
     */
    default: [];

    /**
     * Content before the text, such as an icon. Replaces `@start`.
     */
    start: [];

    /**
     * Content after the text, such as an icon. Replaces `@end`.
     */
    end: [];

    /**
     * A button at the end of the badge, for example to remove it.
     *
     * Yields a `Button` sized for the badge. An icon-only button needs an `aria-label`.
     */
    button: [Button: ComponentLike<ButtonSignature>];
  };
}

export const Badge: TOC<BadgeSignature> = <template>
  <span class="nvp__badge" data-variant={{@variant}} ...attributes>
    {{#if (or (has-block "start") @start)}}
      <span class="nvp__badge__start">{{@start}}{{yield to="start"}}</span>
    {{/if}}

    <span class="nvp__badge__text">{{yield}}</span>

    {{#if (or (has-block "end") @end)}}
      <span class="nvp__badge__end">{{@end}}{{yield to="end"}}</span>
    {{/if}}

    {{#if (has-block "button")}}
      <span class="nvp__badge__button">
        {{yield (component Button variant="bare") to="button"}}
      </span>
    {{/if}}
  </span>
</template>;
