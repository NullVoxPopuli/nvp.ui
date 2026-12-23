import "./variables.css";
import "./avatar.css";

import PersonSvg from "@material-symbols/svg-600/outlined/person-fill.svg";
import { Avatar as PrimitiveAvatar } from "ember-primitives/components/avatar";

import { Icon } from "./-private/icon.gts";

import type { TOC } from "@ember/component/template-only";

export interface AvatarSignature {
  Element: HTMLSpanElement;
  Args: {
    /**
     * The URL of the image.
     */
    src: string;
    /**
     * The alt text of the image.
     */
    alt?: string;
    /**
     * Default: `"medium"`.
     */
    size?: "small" | "medium" | "large";
    /**
     * Milliseconds to wait before the fallback appears, so that it does not flash on fast connections.
     */
    delayMs?: number;
  };
  Blocks: {
    /**
     * Shown while the image loads, or if it fails to load. Usually initials or an icon.
     */
    fallback: [];
  };
}

export interface AvatarGroupSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Sets the overlap of the avatars. Set `@size` on each `Avatar` too.
     */
    size?: "small" | "medium" | "large";
  };
  Blocks: {
    default: [];
  };
}

const orNum = (a: number | undefined, b: number): number => a ?? b;

export const Avatar: TOC<AvatarSignature> = <template>
  <PrimitiveAvatar
    class="nvp__avatar"
    data-size={{or @size "medium"}}
    @src={{@src}}
    ...attributes
    as |avatar|
  >
    <avatar.Image alt={{@alt}} />
    <avatar.Fallback @delayMs={{orNum @delayMs 200}}>
      {{#if (has-block "fallback")}}
        {{yield to="fallback"}}
      {{else}}
        <Icon @svg={{PersonSvg}} width="60%" height="60%" />
      {{/if}}
    </avatar.Fallback>
  </PrimitiveAvatar>
</template>;

export const AvatarGroup: TOC<AvatarGroupSignature> = <template>
  <div class="nvp__avatar-group" data-size={{or @size "medium"}} role="group" ...attributes>
    {{yield}}
  </div>
</template>;
