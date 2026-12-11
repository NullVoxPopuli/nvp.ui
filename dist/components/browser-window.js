import "./browser-window.css"
import AddSvg from '@material-symbols/svg-600/outlined/add.svg';
import ChevronLeftSvg from '@material-symbols/svg-600/outlined/chevron_left.svg';
import ChevronRightSvg from '@material-symbols/svg-600/outlined/chevron_right.svg';
import CloseSvg from '@material-symbols/svg-600/outlined/close.svg';
import CropSquareOutlineSvg from '@material-symbols/svg-600/outlined/crop_square.svg';
import RefreshSvg from '@material-symbols/svg-600/outlined/refresh.svg';
import RemoveSvg from '@material-symbols/svg-600/outlined/remove.svg';
import CropSquareOutlineSharpSvg from '@material-symbols/svg-600/sharp/crop_square.svg';
import { Icon } from './-private/icon.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

;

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
const BrowserWindow = setComponentTemplate(precompileTemplate("<div class=\"nvp__browser-window\" data-os={{if @os @os \"mac\"}} data-tab-style={{if @tabs (resolveTabStyle @tabStyle @os)}} data-flush={{if @flush \"true\"}} data-shadow={{if @shadow \"true\"}} data-grayscale={{if @grayscale \"true\"}} ...attributes>\n  <div class=\"nvp__browser-window__header\">\n    {{#if (isWindows @os)}}\n      {{#if @tabs}}\n        <div class=\"nvp__browser-window__tabs\" role=\"tablist\">\n          {{#each @tabs as |tab index|}}\n            {{!-- The close icon is aria-hidden, so the tab has no semantic children. --}}\n            {{!-- template-lint-disable require-presentational-children --}}\n            <div class=\"nvp__browser-window__tab\" data-active={{if (isFirst index) \"true\"}} role=\"tab\"><span class=\"nvp__browser-window__tab-label\">{{tab}}</span>\n              <Icon @svg={{CloseSvg}} class=\"nvp__browser-window__tab-close\" />\n            </div>\n          {{/each}}\n          <Icon @svg={{AddSvg}} class=\"nvp__browser-window__new-tab\" />\n        </div>\n      {{else}}\n        {{#if @url}}\n          <div class=\"nvp__browser-window__url\">{{@url}}</div>\n        {{/if}}\n      {{/if}}\n      <div class=\"nvp__browser-window__controls\">\n        <Icon @svg={{RemoveSvg}} />\n        <Icon @svg={{CropSquareOutlineSharpSvg}} />\n        <Icon @svg={{CloseSvg}} />\n      </div>\n    {{else if (isUbuntu @os)}}\n      {{#if @tabs}}\n        <div class=\"nvp__browser-window__tabs\" role=\"tablist\">\n          {{#each @tabs as |tab index|}}\n            {{!-- The close icon is aria-hidden, so the tab has no semantic children. --}}\n            {{!-- template-lint-disable require-presentational-children --}}\n            <div class=\"nvp__browser-window__tab\" data-active={{if (isFirst index) \"true\"}} role=\"tab\"><span class=\"nvp__browser-window__tab-label\">{{tab}}</span>\n              <Icon @svg={{CloseSvg}} class=\"nvp__browser-window__tab-close\" />\n            </div>\n          {{/each}}\n          <Icon @svg={{AddSvg}} class=\"nvp__browser-window__new-tab\" />\n        </div>\n      {{else}}\n        {{#if @url}}\n          <div class=\"nvp__browser-window__url\">{{@url}}</div>\n        {{/if}}\n      {{/if}}\n      <div class=\"nvp__browser-window__controls\">\n        <Icon @svg={{RemoveSvg}} />\n        <Icon @svg={{CropSquareOutlineSvg}} />\n        <Icon @svg={{CloseSvg}} />\n      </div>\n    {{else if (isGeneric @os)}}\n      {{#if @tabs}}\n        <div class=\"nvp__browser-window__tabs\" role=\"tablist\">\n          {{#each @tabs as |tab index|}}\n            <div class=\"nvp__browser-window__tab\" data-active={{if (isFirst index) \"true\"}} role=\"tab\">{{tab}}</div>\n          {{/each}}\n        </div>\n      {{else}}\n        {{#if @url}}\n          <div class=\"nvp__browser-window__url\">{{@url}}</div>\n        {{/if}}\n      {{/if}}\n    {{else}}\n      <div class=\"nvp__browser-window__circles\">\n        <div class=\"nvp__browser-window__circle\"></div>\n        <div class=\"nvp__browser-window__circle\"></div>\n        <div class=\"nvp__browser-window__circle\"></div>\n      </div>\n\n      {{#if @tabs}}\n        <div class=\"nvp__browser-window__tabs\" role=\"tablist\">\n          {{#each @tabs as |tab index|}}\n            <div class=\"nvp__browser-window__tab\" data-active={{if (isFirst index) \"true\"}} role=\"tab\">{{tab}}</div>\n          {{/each}}\n        </div>\n      {{else}}\n        {{#if @url}}\n          <div class=\"nvp__browser-window__url\">{{@url}}</div>\n        {{/if}}\n      {{/if}}\n    {{/if}}\n  </div>\n\n  {{#if @tabs}}\n    <div class=\"nvp__browser-window__toolbar\">\n      <Icon @svg={{ChevronLeftSvg}} class=\"nvp__browser-window__nav\" />\n      <Icon @svg={{ChevronRightSvg}} class=\"nvp__browser-window__nav\" />\n      <Icon @svg={{RefreshSvg}} class=\"nvp__browser-window__nav\" />\n\n      {{#if @url}}\n        <div class=\"nvp__browser-window__url\">{{@url}}</div>\n      {{/if}}\n    </div>\n  {{/if}}\n\n  <div class=\"nvp__browser-window__body\">\n    {{yield}}\n  </div>\n</div>", {
  strictMode: true,
  scope: () => ({
    resolveTabStyle,
    isWindows,
    isFirst,
    Icon,
    CloseSvg,
    AddSvg,
    RemoveSvg,
    CropSquareOutlineSharpSvg,
    isUbuntu,
    CropSquareOutlineSvg,
    isGeneric,
    ChevronLeftSvg,
    ChevronRightSvg,
    RefreshSvg
  })
}), templateOnly());
const isWindows = os => os === "windows";
const isUbuntu = os => os === "ubuntu";
const isGeneric = os => os === "generic";
const isFirst = index => index === 0;
function resolveTabStyle(tabStyle, os) {
  if (tabStyle) return tabStyle;
  return os === "mac" || !os ? "safari" : "firefox";
}

export { BrowserWindow };
//# sourceMappingURL=browser-window.js.map
