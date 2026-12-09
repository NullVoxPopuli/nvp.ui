import "./external-link.css";

import { ExternalLink as PrimitiveExternalLink } from "ember-primitives/components/external-link";

import { ArrowUpRightFromSquare } from "./-private/icons/font-awesome.gts";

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
    <ArrowUpRightFromSquare />
  </PrimitiveExternalLink>
</template>;
