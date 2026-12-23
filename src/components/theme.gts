import "./variables.css";

import type { TOC } from "@ember/component/template-only";

/**
 * Sets the theme of its content.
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
