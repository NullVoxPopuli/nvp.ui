import type { ComponentLike } from "@glint/template";

/**
 * A demo that needs the whole screen, at `/demos/<component>/<name>`.
 * The docs page of the component links to it.
 */
export interface Demo {
  /**
   * The file name of the component, as in `src/components/<component>`.
   */
  component: string;
  name: string;
  title: string;
  /**
   * The docs page that the demo page links back to.
   */
  docs: string;
  /**
   * The path of the demo file in the repository, for the link to its code.
   */
  source: string;
  /**
   * The docs pages do not need the code of the demos, so it loads with the demo page.
   */
  load: () => Promise<{ default: ComponentLike }>;
}

export const DEMOS: Demo[] = [
  {
    component: "window-container",
    name: "app-layout",
    title: "App layout",
    docs: "/Docs/3-layout/window-container",
    source: "docs-app/demos/window-container/app-layout.gts",
    load: () => import("./demos/window-container/app-layout.gts"),
  },
];

export function findDemo(component: string, name: string): Demo | undefined {
  return DEMOS.find((demo) => demo.component === component && demo.name === name);
}

export function urlOf(demo: Demo): string {
  return `/demos/${demo.component}/${demo.name}`;
}
