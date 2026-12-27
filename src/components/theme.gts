import "./variables.css";

import type { TOC } from "@ember/component/template-only";

/**
 * The theme class sets `color-scheme`, and every color token follows the scheme.
 */
export const Theme: TOC<{
  Args: {
    name: "light" | "dark";
  };
  Blocks: {
    default: [];
  };
}> = <template>
  <div class="theme-{{@name}}">
    {{yield}}
  </div>
</template>;
