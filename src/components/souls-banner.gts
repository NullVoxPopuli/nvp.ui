import "./variables.css";
import "./souls-banner.css";

import { modifier } from "ember-modifier";

import { Banner } from "./banner.gts";

import type { TOC } from "@ember/component/template-only";

export interface SoulsBannerSignature {
  /**
   * A dark band across the window. It does not block clicks.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * Whether the banner is visible. It does not hide by itself.
     */
    isShowing: boolean;

    /**
     * The color of the message. Default: red.
     */
    color?: string;

    /**
     * Adds a faint copy of the message that grows and fades once. Default: `false`.
     */
    echo?: boolean;
  };
  Blocks: {
    /**
     * The message, for example "You died".
     * CSS makes it uppercase, so write it in normal case for screen readers.
     */
    default: [];
  };
}

const messageColor = modifier((element: HTMLElement, [color]: [string | undefined]) => {
  if (color) {
    element.style.setProperty("--souls-banner-color", color);
  } else {
    element.style.removeProperty("--souls-banner-color");
  }
});

/**
 * A large message in a dark band, like the death screen of a soulslike game.
 */
export const SoulsBanner: TOC<SoulsBannerSignature> = <template>
  <Banner @isShowing={{@isShowing}} class="nvp__souls-banner" {{messageColor @color}} ...attributes>
    <span class="nvp__souls-banner__text">
      <span class="nvp__souls-banner__message">{{yield}}</span>
      {{#if @echo}}
        <span class="nvp__souls-banner__echo" aria-hidden="true" inert>{{yield}}</span>
      {{/if}}
    </span>
  </Banner>
</template>;
