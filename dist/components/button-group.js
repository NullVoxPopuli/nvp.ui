import '../variables-goOgJf2v.js';
import '../focus-C7z7jBjO.js';
import '../button-BPgeLyPB.js';
import '../button-group-o3sOTGbQ.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

/**
 * Joins Buttons, ToggleButtons and Menu triggers into one shape.
 *
 * The group has no style of its own.
 * Its CSS changes the corners and borders of each child.
 * So a child does not need an argument to know where it is.
 */
const ButtonGroup = setComponentTemplate(precompileTemplate("<div class=\"nvp__button-group\" role=\"group\" data-orientation={{if @orientation @orientation \"horizontal\"}} ...attributes>\n  {{yield}}\n</div>", {
  strictMode: true
}), templateOnly());

export { ButtonGroup };
//# sourceMappingURL=button-group.js.map
