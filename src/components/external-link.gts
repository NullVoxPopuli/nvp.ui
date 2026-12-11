import "./variables.css";
import "./external-link.css";

import { ExternalLink as PrimitiveExternalLink } from "ember-primitives/components/external-link";

import OpenInNewSvg from "~icons/material-symbols/open-in-new-outline";

import type { TOC } from "@ember/component/template-only";

export interface Signature {
  Element: HTMLAnchorElement;
  Blocks: {
    default: [];
  };
}

export const ExternalLink: TOC<Signature> = <template>
  <PrimitiveExternalLink class="nvp__external-link" ...attributes>
    <span class="nvp__external-link__link-content">{{yield}}</span>
    <OpenInNewSvg aria-hidden="true" />
  </PrimitiveExternalLink>
</template>;
