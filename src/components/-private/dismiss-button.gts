import CloseSvg from "@material-symbols/svg-600/outlined/close.svg";

import { Button } from "../button.gts";
import { Icon } from "./icon.gts";

import type { TOC } from "@ember/component/template-only";

/**
 * The close button of the StatusBar and the Toast.
 * The icon has no text, so `@label` is the name of the button.
 */
export const DismissButton: TOC<{
  Element: HTMLButtonElement;
  Args: { label: string; onClick: () => void };
}> = <template>
  <Button @variant="bare" @onClick={{@onClick}} aria-label={{@label}} ...attributes>
    <Icon @svg={{CloseSvg}} class="nvp__dismiss-icon" />
  </Button>
</template>;
