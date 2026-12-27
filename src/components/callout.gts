import "./variables.css";
import "./callout.css";

import ImportantSvg from "@material-symbols/svg-600/outlined/feedback-fill.svg";
import TipSvg from "@material-symbols/svg-600/outlined/lightbulb-fill.svg";
import DangerSvg from "@material-symbols/svg-600/outlined/report-fill.svg";
import WarningSvg from "@material-symbols/svg-600/outlined/warning-fill.svg";

import { Icon } from "./-private/icon.gts";

import type { TOC } from "@ember/component/template-only";

export interface CalloutSignature {
  /**
   * The box around the icon, the title and the content.
   */
  Element: HTMLDivElement;
  Args: {
    /**
     * What kind of note this is. It sets the color, the icon and the default title.
     *
     * - `"tip"`: optional advice
     * - `"important"`: something the reader needs to know
     * - `"warning"`: something that can go wrong
     * - `"danger"`: something that can do harm, such as losing data
     */
    variant: "tip" | "important" | "warning" | "danger";

    /**
     * The text next to the icon.
     * Default: the name of the variant, such as `"Warning"`.
     */
    title?: string;
  };
  Blocks: {
    /**
     * The content, for example text, a list or code.
     */
    default: [];
  };
}

const VARIANTS = {
  tip: { title: "Tip", icon: TipSvg },
  important: { title: "Important", icon: ImportantSvg },
  warning: { title: "Warning", icon: WarningSvg },
  danger: { title: "Danger", icon: DangerSvg },
} as const;

const variantOf = (variant: CalloutSignature["Args"]["variant"]) => VARIANTS[variant];

/**
 * A box that makes a part of the page stand out from the text around it.
 *
 * It is part of the content, so screen readers read it in its place on the page.
 * For a message about something that just happened, use a `<StatusBar>` or a `<Toast>`.
 */
export const Callout: TOC<CalloutSignature> = <template>
  <div class="nvp__callout" role="note" data-variant={{@variant}} ...attributes>
    {{#let (variantOf @variant) as |variant|}}
      <div class="nvp__callout__title">
        <Icon @svg={{variant.icon}} class="nvp__callout__icon" />
        <span>{{if @title @title variant.title}}</span>
      </div>
    {{/let}}

    <div class="nvp__callout__content">{{yield}}</div>
  </div>
</template>;
