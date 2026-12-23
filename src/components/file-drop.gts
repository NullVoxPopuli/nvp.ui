import "./variables.css";
import "./focus.css";
import "./file-drop.css";

import { FileDrop as PrimitiveFileDrop } from "ember-primitives/components/file-drop";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  /**
   * The drop zone, a `<label>` around a file `<input>`.
   */
  Element: HTMLLabelElement;
  Args: {
    /**
     * Called with the dropped or picked files that match `@accept`.
     * Not called if none match.
     */
    onFiles: (files: File[]) => void;

    /**
     * The file types to accept, with the syntax of the `accept` attribute of a file input,
     * for example `"video/*"` or `".json,application/json"`.
     */
    accept?: string;

    /**
     * Accept more than one file. Default: `false`.
     */
    multiple?: boolean;
  };
  Blocks: {
    /**
     * The content of the zone. Default: "Drop a file here, or click to choose one".
     *
     * `isDragging` is `true` while files are over the zone.
     */
    default: [{ isDragging: boolean }];
  };
}

/**
 * A drop zone for files. A click opens the file picker.
 */
export const FileDrop: TOC<Signature> = <template>
  <PrimitiveFileDrop
    class="nvp__file-drop"
    @onFiles={{@onFiles}}
    @accept={{@accept}}
    @multiple={{@multiple}}
    ...attributes
    as |zone|
  >
    {{#if (has-block)}}
      {{yield zone}}
    {{else}}
      <span class="nvp__file-drop__text">Drop a file here, or click to choose one</span>
    {{/if}}
  </PrimitiveFileDrop>
</template>;
