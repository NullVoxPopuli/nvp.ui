/**
 * The colors of the Ember brand guidelines: https://emberjs.com/logos/
 */
declare const COLORS: {
    readonly red: "#DB3122";
    readonly black: "#212121";
    readonly white: "#FDFDFD";
};
export type EmberLogoColor = keyof typeof COLORS;
export declare function emberLogoFill(color: EmberLogoColor | undefined): string;
export {};
//# sourceMappingURL=ember-logo-color.d.ts.map