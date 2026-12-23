import "./variables.css";
import "./banner.css";

import { modifier } from "ember-modifier";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * A band across the window, over the page. It does not block clicks.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * Whether the banner is visible. It does not hide by itself.
     */
    isShowing: boolean;

    /**
     * The color of the edges. Default: `"info"`.
     */
    variant?: "info" | "success";
  };
  Blocks: {
    /**
     * The message. Keep it short, for example "URL copied to clipboard".
     */
    default: [];
  };
}

/**
 * The banner joins the top layer once, when it renders,
 * so it shows above the rest of the page.
 * Only a dialog or popover that opens after it goes in front of it.
 */
const showPopover = modifier((element: HTMLElement) => {
  element.showPopover();
});

/**
 * The banner stays in the page while it is hidden,
 * so that screen readers know the live region before the message shows.
 */
export const Banner: TOC<Signature> = <template>
  <div
    class="nvp__banner"
    popover="manual"
    role="status"
    data-showing={{@isShowing}}
    data-variant={{if @variant @variant "info"}}
    {{showPopover}}
    ...attributes
  >
    {{yield}}
  </div>
</template>;
