import "./tabbed-shell-script.css";

import { assert } from "@ember/debug";

import { Tabs } from "./tabs.gts";

import type { Tab } from "./tabs.gts";
import type { TOC } from "@ember/component/template-only";
import type { WithBoundArgs } from "@glint/template";

/**
 * A tab, as an item of `@scripts` or the arguments of `Tab`.
 */
export interface ShellScript {
  /**
   * The text of the tab.
   */
  label: string;

  /**
   * The script. Line breaks are kept.
   */
  script: string;
}

export interface ShellTabArgs extends ShellScript {
  /**
   * Provided by `<TabbedShellScript>`.
   */
  tab: Tab;
}

export interface ShellTabSignature {
  Args: ShellTabArgs;
}

const ShellTab: TOC<ShellTabSignature> = <template>
  <@tab @label={{@label}}>
    <pre class="nvp__tabbed-shell-script__script"><code>{{@script}}</code></pre>
  </@tab>
</template>;

/**
 * Glint cannot reject a block for one member of a signature union,
 * so this checks it at runtime.
 */
function noBlockWithScripts(hasBlock: boolean) {
  assert("<TabbedShellScript> takes @scripts or a block, not both", !hasBlock);
}

/**
 * The form with `@scripts`.
 */
export interface ScriptsSignature {
  Args: {
    /**
     * The tabs, in order.
     */
    scripts: ShellScript[];
  };
  Blocks: {
    default: never;
  };
}

/**
 * The form with a block.
 */
export interface BlockSignature {
  Args: {
    scripts?: undefined;
  };
  Blocks: {
    default: [WithBoundArgs<typeof ShellTab, "tab">];
  };
}

export type TabbedShellScriptSignature = ScriptsSignature | BlockSignature;

/**
 * Shows variants of a shell command in tabs, for example one for each package manager.
 *
 * Pass `@scripts`, or write each tab in the block.
 *
 * @example
 * ```gjs
 * import { TabbedShellScript } from "nvp.ui/tabbed-shell-script";
 *
 * const scripts = [
 *   { label: "pnpm", script: "pnpm add nvp.ui" },
 *   { label: "npm", script: "npm install nvp.ui" },
 * ];
 *
 * <template>
 *   <TabbedShellScript @scripts={{scripts}} />
 * </template>
 * ```
 *
 * @example
 * ```gjs
 * import { TabbedShellScript } from "nvp.ui/tabbed-shell-script";
 *
 * <template>
 *   <TabbedShellScript as |Tab|>
 *     <Tab @label="pnpm" @script="pnpm add nvp.ui" />
 *     <Tab @label="npm" @script="npm install nvp.ui" />
 *   </TabbedShellScript>
 * </template>
 * ```
 */
export const TabbedShellScript: TOC<TabbedShellScriptSignature> = <template>
  <Tabs as |Tab|>
    {{#if @scripts}}
      {{noBlockWithScripts (has-block)}}
      {{#each @scripts as |item|}}
        <ShellTab @tab={{Tab}} @label={{item.label}} @script={{item.script}} />
      {{/each}}
    {{else}}
      {{yield (component ShellTab tab=Tab)}}
    {{/if}}
  </Tabs>
</template>;
