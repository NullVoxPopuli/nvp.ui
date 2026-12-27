import "ember-mobile-menu/themes/android";
import "./variables.css";
import "./application-shell.css";
export { applicationShellScrollElement } from "./application-shell-scroll.ts";
import type { TOC } from "@ember/component/template-only";
export interface ApplicationShellSignature {
    Element: HTMLDivElement;
    Blocks: {
        headerLeft: [];
        headerRight: [];
        nav: [];
        default: [];
    };
}
export declare const ApplicationShell: TOC<ApplicationShellSignature>;
//# sourceMappingURL=application-shell.d.ts.map