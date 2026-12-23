import "./browser-window.css";

import AddSvg from "@material-symbols/svg-600/outlined/add.svg";
import ChevronLeftSvg from "@material-symbols/svg-600/outlined/chevron_left.svg";
import ChevronRightSvg from "@material-symbols/svg-600/outlined/chevron_right.svg";
import CloseSvg from "@material-symbols/svg-600/outlined/close.svg";
import CropSquareOutlineSvg from "@material-symbols/svg-600/outlined/crop_square.svg";
import RefreshSvg from "@material-symbols/svg-600/outlined/refresh.svg";
import RemoveSvg from "@material-symbols/svg-600/outlined/remove.svg";
import CropSquareOutlineSharpSvg from "@material-symbols/svg-600/sharp/crop_square.svg";

import { Icon } from "./-private/icon.gts";

import type { TOC } from "@ember/component/template-only";

export interface BrowserWindowSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The URL in the address bar. Without it, there is no address bar.
     */
    url?: string;

    /**
     * The style of the window.
     *
     * - `"mac"` (default): macOS circles
     * - `"windows"`: Windows icons, on the right
     * - `"ubuntu"`: round GNOME buttons
     * - `"generic"`: no window controls
     */
    os?: "mac" | "windows" | "ubuntu" | "generic";

    /**
     * The labels of the tabs. The first tab is active.
     */
    tabs?: string[];

    /**
     * The style of the tabs.
     *
     * - `"safari"`: pill tabs. The default when `@os` is `"mac"`
     * - `"chrome"`: Material-style tabs
     * - `"firefox"`: Proton-style tabs. The default for every other `@os`
     */
    tabStyle?: "safari" | "chrome" | "firefox";

    /**
     * Removes the padding of the body, for example for an image or an iframe.
     */
    flush?: boolean;

    /**
     * Adds a drop shadow.
     */
    shadow?: boolean;

    /**
     * Removes the color from the macOS circles.
     */
    grayscale?: boolean;
  };
  Blocks: {
    /**
     * The body of the window.
     */
    default: [];
  };
}

/**
 * The tab strip is a picture of tabs: the tabs do nothing,
 * so screen readers skip it instead of announcing tabs.
 */
const Tabs: TOC<{
  Args: {
    tabs: string[];
    /**
     * Close buttons on the tabs, and a new-tab button after them.
     */
    controls?: boolean;
  };
}> = <template>
  <div class="nvp__browser-window__tabs" aria-hidden="true">
    {{#each @tabs as |tab index|}}
      <div class="nvp__browser-window__tab" data-active={{if (isFirst index) "true"}}>
        {{~#if @controls~}}
          <span class="nvp__browser-window__tab-label">{{tab}}</span>
          <Icon @svg={{CloseSvg}} class="nvp__browser-window__tab-close" />
        {{~else~}}
          {{tab}}
        {{~/if~}}
      </div>
    {{/each}}
    {{#if @controls}}
      <Icon @svg={{AddSvg}} class="nvp__browser-window__new-tab" />
    {{/if}}
  </div>
</template>;

/**
 * A mock browser window for demos, docs, and screenshots.
 *
 * Inspired by [zachleat/browser-window](https://github.com/zachleat/browser-window).
 *
 * @example
 * ```gts
 * import { BrowserWindow } from "nvp.ui/browser-window";
 *
 * <template>
 *   <BrowserWindow @url="https://example.com" @tabs={{array "Home" "About"}}>
 *     <p>Hello world!</p>
 *   </BrowserWindow>
 * </template>
 * ```
 */
export const BrowserWindow: TOC<BrowserWindowSignature> = <template>
  <div
    class="nvp__browser-window"
    data-os={{if @os @os "mac"}}
    data-tab-style={{if @tabs (resolveTabStyle @tabStyle @os)}}
    data-flush={{if @flush "true"}}
    data-shadow={{if @shadow "true"}}
    data-grayscale={{if @grayscale "true"}}
    ...attributes
  >
    <div class="nvp__browser-window__header">
      {{#if (isWindows @os)}}
        {{#if @tabs}}
          <Tabs @tabs={{@tabs}} @controls={{true}} />
        {{else}}
          {{#if @url}}
            <div class="nvp__browser-window__url">{{@url}}</div>
          {{/if}}
        {{/if}}
        <div class="nvp__browser-window__controls">
          <Icon @svg={{RemoveSvg}} />
          <Icon @svg={{CropSquareOutlineSharpSvg}} />
          <Icon @svg={{CloseSvg}} />
        </div>
      {{else if (isUbuntu @os)}}
        {{#if @tabs}}
          <Tabs @tabs={{@tabs}} @controls={{true}} />
        {{else}}
          {{#if @url}}
            <div class="nvp__browser-window__url">{{@url}}</div>
          {{/if}}
        {{/if}}
        <div class="nvp__browser-window__controls">
          <Icon @svg={{RemoveSvg}} />
          <Icon @svg={{CropSquareOutlineSvg}} />
          <Icon @svg={{CloseSvg}} />
        </div>
      {{else if (isGeneric @os)}}
        {{#if @tabs}}
          <Tabs @tabs={{@tabs}} />
        {{else}}
          {{#if @url}}
            <div class="nvp__browser-window__url">{{@url}}</div>
          {{/if}}
        {{/if}}
      {{else}}
        <div class="nvp__browser-window__circles">
          <div class="nvp__browser-window__circle"></div>
          <div class="nvp__browser-window__circle"></div>
          <div class="nvp__browser-window__circle"></div>
        </div>

        {{#if @tabs}}
          <Tabs @tabs={{@tabs}} />
        {{else}}
          {{#if @url}}
            <div class="nvp__browser-window__url">{{@url}}</div>
          {{/if}}
        {{/if}}
      {{/if}}
    </div>

    {{#if @tabs}}
      <div class="nvp__browser-window__toolbar">
        <Icon @svg={{ChevronLeftSvg}} class="nvp__browser-window__nav" />
        <Icon @svg={{ChevronRightSvg}} class="nvp__browser-window__nav" />
        <Icon @svg={{RefreshSvg}} class="nvp__browser-window__nav" />

        {{#if @url}}
          <div class="nvp__browser-window__url">{{@url}}</div>
        {{/if}}
      </div>
    {{/if}}

    <div class="nvp__browser-window__body">
      {{yield}}
    </div>
  </div>
</template>;

const isWindows = (os: string | undefined) => os === "windows";
const isUbuntu = (os: string | undefined) => os === "ubuntu";
const isGeneric = (os: string | undefined) => os === "generic";
const isFirst = (index: number) => index === 0;

function resolveTabStyle(tabStyle: string | undefined, os: string | undefined): string {
  if (tabStyle) return tabStyle;

  return os === "mac" || !os ? "safari" : "firefox";
}
