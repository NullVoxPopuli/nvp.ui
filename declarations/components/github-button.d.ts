import "./variables.css";
import "./focus.css";
import "./button.css";
import "./github-button.css";
import "./-private/sr-only.css";
import type { TOC } from "@ember/component/template-only";
export interface Signature {
    /**
     * The `<a>` element. It opens the page in a new tab.
     */
    Element: HTMLAnchorElement;
    Args: {
        /**
         * The repository, as `"org/repo"` or as a full URL.
         * A name goes to `https://github.com/org/repo`. A full URL is used as it is.
         */
        repo: string;
    };
    Blocks: {
        /**
         * The text of the link. The default is "GitHub".
         */
        default: [];
    };
}
/**
 * A link to a GitHub repository, with the look of a Button.
 */
export declare const GitHubButton: TOC<Signature>;
//# sourceMappingURL=github-button.d.ts.map