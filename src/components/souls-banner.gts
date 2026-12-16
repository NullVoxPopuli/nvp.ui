import "./variables.css";
import "./souls-banner.css";

import { modifier } from "ember-modifier";

import { Banner } from "./banner.gts";

import type { TOC } from "@ember/component/template-only";

export interface SoulsBannerSignature {
  /**
   * The `Banner` element: a dark band across the middle of the window.
   * The page under it still takes the clicks.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * Shows the message. The band fades in, and the message slowly grows.
     *
     * You own the time: set it back to `false` when the message must go away.
     */
    isShowing: boolean;

    /**
     * The color of the message, as any CSS color.
     * Default: a dark red, for "You died".
     */
    color?: string;
  };
  Blocks: {
    /**
     * The message, for example "You died" or "Humanity restored".
     * It shows in capital letters, so write it in normal case for screen readers.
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
 *
 * The echo is a copy of the message that grows and fades once each time
 * the message shows. It is `aria-hidden` and `inert`, so screen readers
 * read the message once.
 */
export const SoulsBanner: TOC<SoulsBannerSignature> = <template>
  <Banner @isShowing={{@isShowing}} class="nvp__souls-banner" {{messageColor @color}} ...attributes>
    <span class="nvp__souls-banner__text">
      <span class="nvp__souls-banner__message">{{yield}}</span>
      <span class="nvp__souls-banner__echo" aria-hidden="true" inert>{{yield}}</span>
    </span>
  </Banner>
</template>;
