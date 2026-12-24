import Component from "@glimmer/component";
import type Owner from "@ember/owner";
interface Signature {
    Blocks: {
        default: [];
    };
}
/**
 * Keeps a `theme-light` or `theme-dark` class on `<body>` while it is rendered.
 *
 * ember-primitives reads the saved scheme from localStorage, or else the
 * `prefers-color-scheme` of the user, when `ember-primitives/color-scheme` loads.
 */
export declare class Shell extends Component<Signature> {
    constructor(owner: Owner, args: object);
}
export {};
//# sourceMappingURL=shell.d.ts.map