import "./variables.css";
import "./external-link.css";

import OpenInNewSvg from "@material-symbols/svg-600/outlined/open_in_new.svg";
import { ExternalLink as PrimitiveExternalLink } from "ember-primitives/components/external-link";

import { Icon } from "./-private/icon.gts";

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
    <Icon @svg={{OpenInNewSvg}} />
  </PrimitiveExternalLink>
</template>;
