import "../variables.css";
import "../focus.css";
import "./window-frame.css";

import CloseFullscreenSvg from "@material-symbols/svg-600/outlined/close_fullscreen.svg";
import OpenInFullSvg from "@material-symbols/svg-600/outlined/open_in_full.svg";

import { Button } from "../button.gts";
import { DismissButton } from "./dismiss-button.gts";
import { Icon } from "./icon.gts";

import type { TOC } from "@ember/component/template-only";
import type { ModifierLike } from "@glint/template";

/**
 * The arguments that a `FloatingWindow` and a `Tile` share.
 */
export interface WindowFrameArgs {
  /**
   * The heading in the title bar, and the accessible name of the window.
   */
  title: string;

  /**
   * Called when the user clicks the close button, or presses Escape with focus in the window.
   * Remove the window here.
   *
   * Without it, there is no close button.
   */
  onClose?: () => void;

  /**
   * The accessible name of the close button. Default: `"Close"`.
   */
  closeLabel?: string;

  /**
   * Set to `false` to remove the title bar and its buttons. Default: `true`.
   *
   * A strip at the top then appears on hover, to drag the window.
   * Escape still calls `@onClose`.
   */
  decorations?: boolean;
}

export interface WindowFrameBlocks {
  /**
   * The body. It scrolls when its content does not fit.
   */
  default: [];

  /**
   * Content at the bottom of the window, such as buttons.
   */
  footer: [];
}

/**
 * The title bar, the body and the footer, inside a `<dialog>` or a `<section>`.
 * `@moveWith` is what a drag on the title bar does: move a floating window, or move a tile.
 */
export const Frame: TOC<{
  Args: WindowFrameArgs & {
    titleId: string;
    /**
     * Only a tile can be maximized. Without it, there is no maximize button.
     */
    onMaximize?: () => void;
    maximized?: boolean;
    moveWith: ModifierLike<{ Element: HTMLElement }>;
    hasFooter: boolean;
  };
  Blocks: WindowFrameBlocks;
}> = <template>
  {{#if (eq @decorations false)}}
    <div class="nvp__window__drag-strip" aria-hidden="true" {{@moveWith}}></div>
  {{else}}
    <div class="nvp__window__title-bar" {{@moveWith}}>
      <h2 id={{@titleId}} class="nvp__window__title">{{@title}}</h2>

      {{#if @onMaximize}}
        {{! One button for both, so the focus stays on it. }}
        <Button
          @variant="bare"
          @onClick={{@onMaximize}}
          class="nvp__window__maximize"
          aria-label={{if @maximized "Restore" "Maximize"}}
        >
          {{#if @maximized}}
            <Icon @svg={{CloseFullscreenSvg}} />
          {{else}}
            <Icon @svg={{OpenInFullSvg}} />
          {{/if}}
        </Button>
      {{/if}}

      {{#if @onClose}}
        <DismissButton
          class="nvp__window__close"
          @label={{if @closeLabel @closeLabel "Close"}}
          @onClick={{@onClose}}
        />
      {{/if}}
    </div>
  {{/if}}

  <div class="nvp__window__body">
    {{yield}}
  </div>

  {{#if @hasFooter}}
    <div class="nvp__window__footer">
      {{yield to="footer"}}
    </div>
  {{/if}}
</template>;
