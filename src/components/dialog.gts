import "./variables.css";
import "./focus.css";
import "./dialog.css";

import { uniqueId } from "@ember/helper";

import CloseSvg from "@material-symbols/svg-600/outlined/close.svg";
import { Modal } from "ember-primitives/components/dialog";

import { dragDialog } from "./-private/drag-dialog.ts";
import { Icon } from "./-private/icon.gts";
import { Button } from "./button.gts";

import type { TOC } from "@ember/component/template-only";
import type { ModifierLike, WithBoundArgs } from "@glint/template";
import type { Signature as ModalSignature } from "ember-primitives/components/dialog";

type PrimitiveDialog = ModalSignature["Blocks"]["default"][0]["Dialog"];

export interface DialogContentSignature {
  /**
   * The `<dialog>` element. To close it with a click on the backdrop, set `closedby="any"`.
   */
  Element: HTMLDialogElement;
  Args: {
    /**
     * The heading in the title bar, and the accessible name of the dialog.
     */
    title: string;

    /**
     * The accessible name of the close button. Default: `"Close"`.
     */
    closeLabel?: string;

    /**
     * @internal
     */
    Dialog: PrimitiveDialog;

    /**
     * @internal
     */
    close: () => void;
  };
  Blocks: {
    /**
     * The body. It scrolls when the dialog is taller than the viewport.
     */
    default: [{ close: () => void }];

    /**
     * Content at the bottom of the dialog, such as buttons.
     */
    footer: [{ close: () => void }];
  };
}

export interface Signature {
  Args: {
    /**
     * Opens or closes the dialog when the value changes.
     * The dialog keeps its own state, so you do not need to update this when it closes.
     */
    open?: boolean;

    /**
     * Called when the dialog closes, with its `returnValue`.
     *
     * A `<form method="dialog">` sets that to the `value` of the submit button.
     */
    onClose?: (returnValue: string) => void;
  };
  Blocks: {
    default: [
      {
        /**
         * Whether the dialog is open.
         */
        isOpen: boolean;

        /**
         * Opens the dialog.
         */
        open: () => void;

        /**
         * Closes the dialog.
         */
        close: () => void;

        /**
         * A modifier for the button that opens the dialog.
         * Focus returns to that button when the dialog closes.
         */
        focusOnClose: ModifierLike<{ Element: HTMLElement }>;

        /**
         * The dialog. Render it once.
         */
        Dialog: WithBoundArgs<typeof DialogContent, "Dialog" | "close">;
      },
    ];
  };
}

const DialogContent: TOC<DialogContentSignature> = <template>
  {{#let (uniqueId) as |titleId|}}
    <@Dialog class="nvp__dialog" aria-labelledby={{titleId}} ...attributes>
      <div class="nvp__dialog__title-bar" {{dragDialog}}>
        <h2 id={{titleId}} class="nvp__dialog__title">{{@title}}</h2>

        <Button
          @variant="bare"
          @onClick={{@close}}
          class="nvp__dialog__close"
          aria-label={{if @closeLabel @closeLabel "Close"}}
        >
          <Icon @svg={{CloseSvg}} width="16" height="16" />
        </Button>
      </div>

      <div class="nvp__dialog__body">
        {{yield (hash close=@close)}}
      </div>

      {{#if (has-block "footer")}}
        <div class="nvp__dialog__footer">
          {{yield (hash close=@close) to="footer"}}
        </div>
      {{/if}}
    </@Dialog>
  {{/let}}
</template>;

/**
 * A modal `<dialog>` with a title bar, a body, and an optional footer.
 * The user can drag it by the title bar.
 */
export const Dialog: TOC<Signature> = <template>
  <Modal @open={{@open}} @onClose={{@onClose}} as |m|>
    {{yield
      (hash
        isOpen=m.isOpen
        open=m.open
        close=m.close
        focusOnClose=m.focusOnClose
        Dialog=(component DialogContent Dialog=m.Dialog close=m.close)
      )
    }}
  </Modal>
</template>;
