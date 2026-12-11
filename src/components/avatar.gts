import "./variables.css";
import "./avatar.css";

import { Avatar as PrimitiveAvatar } from "ember-primitives/components/avatar";

import PersonSvg from "~icons/material-symbols/person";

import type { TOC } from "@ember/component/template-only";

export interface AvatarSignature {
  Element: HTMLSpanElement;
  Args: {
    /**
     * The image URL for the avatar
     */
    src: string;
    /**
     * Alt text for the avatar image (used for accessibility)
     */
    alt?: string;
    /**
     * Size variant
     */
    size?: "small" | "medium" | "large";
    /**
     * Milliseconds to wait before showing fallback content.
     * Prevents flashing for fast connections.
     */
    delayMs?: number;
  };
  Blocks: {
    /**
     * Content to show when the image fails to load or while loading.
     * Typically initials or an icon.
     */
    fallback: [];
  };
}

export interface AvatarGroupSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Size variant applied to the group layout spacing.
     * Individual avatars still need their own @size.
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
        <PersonSvg class="nvp__avatar__person" aria-hidden="true" />
      {{/if}}
    </avatar.Fallback>
  </PrimitiveAvatar>
</template>;

export const AvatarGroup: TOC<AvatarGroupSignature> = <template>
  <div class="nvp__avatar-group" data-size={{or @size "medium"}} role="group" ...attributes>
    {{yield}}
  </div>
</template>;
