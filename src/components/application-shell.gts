import "ember-mobile-menu/themes/android";
import "./application-shell.css";

import { on } from "@ember/modifier";
import { htmlSafe } from "@ember/template";

// @ts-expect-error no types for the mobile-menu
import MenuWrapper from "ember-mobile-menu/components/mobile-menu-wrapper";

import { Header } from "./header.gts";
import { Shell } from "./shell.gts";

import type { TOC } from "@ember/component/template-only";

function menuProgress(position: number) {
  return htmlSafe(`--menu-progress: ${position ?? 0}`);
}

/**
 * ember-mobile-menu starts with a 15px edge zone.
 *
 * In iOS Safari, ember-mobile-menu ignores the outer 15px,
 * so that the browser back swipe still works.
 * With a 15px zone, that leaves nothing to swipe from.
 *
 * 24px is the padding of the content pane.
 * The zone covers that gutter and no content.
 *
 * A wider zone reaches into the content.
 * Then the menu takes swipes that start on a code block or a range slider.
 * The code block does not scroll, and the slider does not move.
 */
const DEFAULT_SWIPE_EDGE_WIDTH = 24;

function swipeEdgeWidth(width: number | undefined): number {
  return width ?? DEFAULT_SWIPE_EDGE_WIDTH;
}

export interface ApplicationShellSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Width in pixels of the strip at the left edge
     * where a swipe to the right opens the mobile menu.
     *
     * Defaults to 24, the side padding of the content.
     *
     * Use -1 to let a swipe start anywhere.
     */
    swipeEdgeWidth?: number;
  };
  Blocks: {
    headerLeft: [];
    headerRight: [];
    nav: [];
    default: [];
  };
}

export const ApplicationShell: TOC<ApplicationShellSignature> = <template>
  <Shell>
    <MenuWrapper @embed={{true}} @openDetectionWidth={{swipeEdgeWidth @swipeEdgeWidth}} as |mmw|>
      <mmw.MobileMenu @mode="push" @maxWidth={{200}} as |mm|>
        {{! template-lint-disable no-invalid-interactive }}
        <div role="presentation" {{on "click" mm.actions.close}}>
          {{yield to="nav"}}
        </div>
      </mmw.MobileMenu>

      <mmw.Content>
        <Header>
          <:left>
            <mmw.Toggle>
              <span class="nvp__hamburger" style={{menuProgress mmw.relativePosition}}>
                <span class="nvp__hamburger__bar"></span>
                <span class="nvp__hamburger__bar"></span>
                <span class="nvp__hamburger__bar"></span>
              </span>
            </mmw.Toggle>
            {{yield to="headerLeft"}}
          </:left>
          <:right>
            {{yield to="headerRight"}}
          </:right>
        </Header>

        <div class="nvp__application-shell__layout">
          <div class="nvp__application-shell__sidebar">
            {{yield to="nav"}}
          </div>
          <main class="nvp__application-shell__content">
            {{yield}}
          </main>
        </div>
      </mmw.Content>
    </MenuWrapper>
  </Shell>
</template>;
