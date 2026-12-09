import "../docs.css";

import Component from "@glimmer/component";
import { service } from "@ember/service";

import { pascalCase, sentenceCase } from "change-case";
import { pageTitle } from "ember-page-title";
import { castToBoolean, qp, withQP } from "ember-primitives/qp";
import Route from "ember-route-template";
import { docsManager, isIndex, isPageTree } from "kolay";
import { Search } from "kolay/components";

import {
  ApplicationShell,
  Button,
  ExternalLink,
  KeyCombo,
  Navigation,
  NavigationList,
  ThemeToggle,
} from "#src/index.ts";
import { abbreviatedSha } from "~build/git";

import type RouterService from "@ember/routing/router-service";
import type { Page, PageTree } from "kolay";

/**
 * The sidebar composes <Navigation> + <NavigationList> directly from
 * kolay's docs manifest: one labelled list per collection, one entry
 * per page. Kolay is data-only here.
 */
class SideNav extends Component<{ Element: HTMLElement }> {
  @service declare router: RouterService;

  get docs() {
    return docsManager(this);
  }

  /**
   * kolay's `tree` follows the URL, and on `/` that is the empty
   * root group. The nav always lists the Docs group instead.
   */
  get groups(): PageTree[] {
    const tree = this.docs.manifest?.groups.find((group) => group.name === "Docs")?.tree;

    if (!tree || !("pages" in tree)) return [];

    return tree.pages.filter((page) => isPageTree(page));
  }

  isCurrent = (page: Page) => {
    if (page.path === "/") return false;

    const url = this.router.currentURL?.split(/[?#]/)[0];

    // Match whole path segments, so that e.g. /navigation is not
    // considered "current" while viewing /navigation-list
    return url === page.path || (url?.startsWith(`${page.path}/`) ?? false);
  };

  <template>
    <Navigation aria-label="Documentation" ...attributes>
      {{#each this.groups as |group|}}
        <NavigationList @label={{groupName group.name}}>
          {{#each (pagesOf group) as |page|}}
            <li>
              <a href={{page.path}} aria-current={{if (this.isCurrent page) "page"}}>
                {{nameFor page}}
              </a>
            </li>
          {{/each}}
        </NavigationList>
      {{/each}}

      <p class="docs-nav__meta">
        Built from
        <a href="https://github.com/NullVoxPopuli/nvp.ui/commit/{{abbreviatedSha}}">
          {{abbreviatedSha}}
        </a>
      </p>
    </Navigation>
  </template>
}

const MagnifyingGlass = <template>
  <svg
    class="docs-search__icon"
    aria-hidden="true"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    stroke-width="2"
    stroke-linecap="round"
  ><circle cx="11" cy="11" r="6.5" /><path d="m16 16 5 5" /></svg>
</template>;

export default Route(
  <template>
    {{pageTitle "nvp.ui"}}

    <div class="app-root" data-show-code={{castToBoolean (qp "code")}}>
      <ApplicationShell>
        <:headerLeft>
          <a class="docs-brand" href="/">nvp.ui</a>
        </:headerLeft>
        <:headerRight>
          <Search>
            <:trigger as |open focusOnClose|>
              <Button class="docs-search" aria-label="Search" @onClick={{open}} {{focusOnClose}}>
                <:start><MagnifyingGlass /></:start>
                <:text>Search</:text>
                <:end><KeyCombo @keys="Ctrl+K" @mac="⌘+K" /></:end>
              </Button>
            </:trigger>
          </Search>
          {{#if (castToBoolean (qp "code"))}}
            <a class="nvp__button docs-show-code" href={{withQP "code" "0"}}>Hide code</a>
          {{else}}
            <a class="nvp__button docs-show-code" href={{withQP "code" "1"}}>Show code</a>
          {{/if}}
          <ExternalLink href="https://github.com/NullVoxPopuli/nvp.ui">GitHub</ExternalLink>
          <ThemeToggle />
        </:headerRight>
        <:nav>
          <SideNav />
        </:nav>
        <:default>
          {{outlet}}
        </:default>
      </ApplicationShell>
    </div>

    <style>
      /*
       * The size container is the opt-in for the "tall" half of
       * <Header @position="auto">: aspect-ratio queries need size
       * containment, which the shell's inline-size wrapper cannot
       * provide. Requires the definite height (size containment
       * would collapse an auto-height box to nothing).
       */
      .app-root {
        height: 100dvh;
        container-type: size;
      }
    </style>
  </template>,
);

function pagesOf(group: PageTree): Page[] {
  return group.pages.filter((page): page is Page => !isPageTree(page) && !isIndex(page));
}

/**
 * Collection directories are prefixed with a number to control
 * their order (e.g. "1-get-started") -- that prefix is not part
 * of the display name.
 */
function groupName(name: string) {
  return sentenceCase(name.replace(/^\d+[-_.\s]*/, ""));
}

function nameFor(x: Page) {
  // This page renders the repo-root DESIGN.md, so it is labeled as that file
  if (x.name === "design") {
    return "Design.md";
  }

  // We defined componentName via json file

  if ("componentName" in x) {
    return `${x.componentName as string}`;
  }

  if (x.path.includes("/components/")) {
    return `<${pascalCase(x.name)} />`;
  }

  return sentenceCase(x.name);
}
