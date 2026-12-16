import "../docs.css";

import Component from "@glimmer/component";
import { service } from "@ember/service";

import CodeSvg from "@material-symbols/svg-600/outlined/code.svg";
import CodeOffSvg from "@material-symbols/svg-600/outlined/code_off.svg";
import SearchIconSvg from "@material-symbols/svg-600/outlined/search.svg";
import { pascalCase, sentenceCase } from "change-case";
import { pageTitle } from "ember-page-title";
import { Switch } from "ember-primitives/components/switch";
import { castToBoolean, qp, withQP } from "ember-primitives/qp";
import Route from "ember-route-template";
import { docsManager, isIndex, isPageTree } from "kolay";
import { Search } from "kolay/components";

import { Icon } from "#src/components/-private/icon.gts";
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

/**
 * The phone header has no room for the "Show code" link,
 * so it gets a switch in the look of <ThemeToggle>.
 * Like the link, it keeps the state in `?code`.
 */
class CodeToggle extends Component {
  @service declare router: RouterService;

  get isShown() {
    return castToBoolean(this.router.currentRoute?.queryParams.code as string | undefined);
  }

  toggle = () => {
    const url = new URL(this.router.currentURL ?? "/", location.origin);

    url.searchParams.set("code", this.isShown ? "0" : "1");

    void this.router.transitionTo(`${url.pathname}${url.search}`);
  };

  <template>
    <Switch class="nvp__site-theme-toggle docs-code-toggle" as |s|>
      <s.Control name="show-code" checked={{this.isShown}} {{on "change" this.toggle}} />
      <s.Label>
        <span class="nvp__sr-only">Show code</span>
        <Icon @svg={{CodeSvg}} class="docs-code-toggle__on" />
        <Icon @svg={{CodeOffSvg}} class="docs-code-toggle__off" />
        <span class="ball nvp__button"></span>
      </s.Label>
    </Switch>
  </template>
}

/**
 * A demo page at `/demos/...` gets the whole screen, with no docs header or sidebar.
 */
class Frame extends Component<{ Blocks: { default: [isDemo: boolean] } }> {
  @service declare router: RouterService;

  get isDemo() {
    return this.router.currentRouteName === "demo";
  }

  <template>{{yield this.isDemo}}</template>
}

export default Route(
  <template>
    {{pageTitle "nvp.ui"}}

    <Frame as |isDemo|>
      {{#if isDemo}}
        {{outlet}}
      {{else}}
        <div class="app-root" data-show-code={{castToBoolean (qp "code")}}>
          <ApplicationShell>
            <:headerLeft>
              <a class="docs-brand" href="/">nvp.ui</a>
            </:headerLeft>
            <:headerRight>
              <Search>
                <:trigger as |open focusOnClose|>
                  <Button class="docs-search" @onClick={{open}} {{focusOnClose}}>
                    <:start><Icon @svg={{SearchIconSvg}} class="docs-search__icon" /></:start>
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
              <CodeToggle />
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
      {{/if}}
    </Frame>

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
