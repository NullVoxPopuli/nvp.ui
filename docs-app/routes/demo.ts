import Route from "@ember/routing/route";

import { findDemo } from "../demos.ts";

import type { Demo } from "../demos.ts";
import type { ComponentLike } from "@glint/template";

export interface DemoModel {
  demo: Demo;
  Demo: ComponentLike;
}

export default class DemoRoute extends Route {
  async model(params: { component: string; demo: string }): Promise<DemoModel> {
    const demo = findDemo(params.component, params.demo);

    if (!demo) {
      throw new Error(`There is no demo "${params.demo}" for ${params.component}`);
    }

    const loaded = await demo.load();

    return { demo, Demo: loaded.default };
  }
}
