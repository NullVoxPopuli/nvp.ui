/**
 * Shows a `FloatingWindow`, a `<dialog>`, without a backdrop.
 * A `Tile` is a `<section>` in the page, so it does not open, and it does not take the focus.
 * The window that last got the focus or a pointer press is in front.
 *
 * When the window goes away with the focus in it,
 * the focus goes back to where it was before the window opened.
 */
export declare const windowStack: import("ember-modifier").FunctionBasedModifier<{
    Args: {
        Positional: [(() => void) | undefined];
        Named: import("ember-modifier/-private/signature").EmptyObject;
    };
    Element: HTMLElement;
}>;
//# sourceMappingURL=window-stack.d.ts.map