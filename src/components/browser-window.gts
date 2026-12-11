import "./browser-window.css";

import AddSvg from "~icons/material-symbols/add-outline";
import ChevronLeftSvg from "~icons/material-symbols/chevron-left-outline";
import ChevronRightSvg from "~icons/material-symbols/chevron-right-outline";
import CloseSvg from "~icons/material-symbols/close-outline";
import CropSquareOutlineSvg from "~icons/material-symbols/crop-square-outline";
import CropSquareOutlineSharpSvg from "~icons/material-symbols/crop-square-outline-sharp";
import RefreshSvg from "~icons/material-symbols/refresh-outline";
import RemoveSvg from "~icons/material-symbols/remove-outline";

import type { TOC } from "@ember/component/template-only";

export interface BrowserWindowSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * URL displayed in the address bar.
     * If omitted, no URL bar is shown.
     */
    url?: string;

    /**
     * Which browser chrome style to render.
     *
     * - `"mac"` (default) — macOS traffic-light circles
     * - `"windows"` — Windows-style minimize / maximize / close icons (right-aligned)
     * - `"ubuntu"` — Ubuntu/GNOME-style with rounded close / minimize / maximize buttons
     * - `"generic"` — Plain bar with no window controls
     */
    os?: "mac" | "windows" | "ubuntu" | "generic";

    /**
     * Tab labels to display in a tab bar.
     * The first tab is rendered as active.
     */
    tabs?: string[];

    /**
     * Which tab visual style to use.
     *
     * - `"safari"` — rounded pill tabs (default when `@os` is `"mac"`)
     * - `"chrome"` — Material-style rounded rectangle tabs
     * - `"firefox"` — Proton-style rounded rectangle tabs
     *
     * Defaults to `"safari"` when `@os` is `"mac"`, `"firefox"` otherwise.
     */
    tabStyle?: "safari" | "chrome" | "firefox";

    /**
     * Remove padding from the content area and let content
     * (images, iframes) fill edge-to-edge.
     */
    flush?: boolean;

    /**
     * Add a layered drop shadow to the window.
     */
    shadow?: boolean;

    /**
     * Render the traffic-light circles in grayscale (macOS style only).
     */
    grayscale?: boolean;
  };
  Blocks: {
    /**
     * The content rendered inside the browser window body.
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
          <CloseSvg aria-hidden="true" class="nvp__browser-window__tab-close" />
        {{~else~}}
          {{tab}}
        {{~/if~}}
      </div>
    {{/each}}
    {{#if @controls}}
      <AddSvg aria-hidden="true" class="nvp__browser-window__new-tab" />
    {{/if}}
  </div>
</template>;

/**
 * A browser window mockup for demos and documentation.
 *
 * Inspired by [zachleat/browser-window](https://github.com/zachleat/browser-window).
 *
 * @example Basic usage (macOS style)
 * ```gts
 * import { BrowserWindow } from "nvp.ui/browser-window";
 *
 * <template>
 *   <BrowserWindow @url="https://example.com">
 *     <p>Hello world!</p>
 *   </BrowserWindow>
 * </template>
 * ```
 *
 * @example With tabs
 * ```gts
 * import { BrowserWindow } from "nvp.ui/browser-window";
 *
 * <template>
 *   <BrowserWindow
 *     @url="https://example.com"
 *     @tabs={{(Array "Home" "About" "Contact")}}
 *   >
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
          <RemoveSvg aria-hidden="true" />
          <CropSquareOutlineSharpSvg aria-hidden="true" />
          <CloseSvg aria-hidden="true" />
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
          <RemoveSvg aria-hidden="true" />
          <CropSquareOutlineSvg aria-hidden="true" />
          <CloseSvg aria-hidden="true" />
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
        <ChevronLeftSvg aria-hidden="true" class="nvp__browser-window__nav" />
        <ChevronRightSvg aria-hidden="true" class="nvp__browser-window__nav" />
        <RefreshSvg aria-hidden="true" class="nvp__browser-window__nav" />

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
