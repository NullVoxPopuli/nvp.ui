import EmberRouter from "@ember/routing/router";

import { properLinks } from "ember-primitives/proper-links";
import { scrollRestoration } from "ember-primitives/scroll-restoration";
import { addRoutes } from "kolay";

import { applicationShellScrollElement } from "#src/index.ts";

import config from "./config.ts";

@properLinks({
  ignore: ["/tests"],
})
/**
 * kolay pages load after the transition,
 * so page.gts renders restoreScroll once the content is on the page.
 */
@scrollRestoration({ manual: true, element: applicationShellScrollElement })
export default class Router extends EmberRouter {
  location = config.locationType;
  rootURL = config.rootURL;
}

Router.map(function () {
  this.route("demo", { path: "/demos/:component/:demo" });
  addRoutes(this);
});
