import "./variables.css";
import "./focus.css";
import "./button.css";
import "./github-button.css";
import "./-private/sr-only.css";

import { ExternalLink } from "ember-primitives/components/external-link";

import { githubUrl } from "./-private/github-url.ts";
import { GitHubLogo } from "./github-logo.gts";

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
export const GitHubButton: TOC<Signature> = <template>
  <ExternalLink class="nvp__button nvp__github-button" href={{githubUrl @repo}} ...attributes>
    <GitHubLogo />
    <span class="nvp__github-button__text">
      {{~#if (has-block)}}{{yield}}{{else}}GitHub{{/if~}}
    </span>
  </ExternalLink>
</template>;
