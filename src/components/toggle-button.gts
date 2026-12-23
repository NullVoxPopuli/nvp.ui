import { Button } from "./button.gts";

import type { Signature as ButtonSignature } from "./button.gts";
import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The `<button>` element.
   */
  Element: ButtonSignature["Element"];
  Args: {
    /**
     * Whether the button is pressed. Sets `aria-pressed`.
     */
    pressed: boolean;

    /**
     * The reason the button is disabled, as on `Button`.
     */
    disabled?: ButtonSignature["Args"]["disabled"];

    /**
     * A hint that appears on hover and keyboard focus, as on `Button`.
     */
    tooltip?: ButtonSignature["Args"]["tooltip"];

    /**
     * Called when the user clicks the button. Update `@pressed` here.
     */
    onClick?: ButtonSignature["Args"]["onClick"];

    /**
     * The color of the button.
     */
    variant?: ButtonSignature["Args"]["variant"];

    /**
     * Text or an emoji before the content.
     */
    start?: ButtonSignature["Args"]["start"];

    /**
     * Text or an emoji after the content.
     */
    end?: ButtonSignature["Args"]["end"];
  };
  Blocks: {
    /**
     * The content of the button.
     */
    default: [];
  };
}

export const ToggleButton: TOC<Signature> = <template>
  <Button
    aria-pressed={{if @pressed "true" "false"}}
    ...attributes
    @disabled={{@disabled}}
    @tooltip={{@tooltip}}
    @onClick={{@onClick}}
    @variant={{@variant}}
    @start={{@start}}
    @end={{@end}}
  >
    {{yield}}
  </Button>
</template>;
