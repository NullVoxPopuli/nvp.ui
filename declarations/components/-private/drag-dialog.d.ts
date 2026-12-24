/**
 * Moves the `<dialog>` that holds the element when a pointer drags the element.
 *
 * The move is a `translate`, so the browser keeps the dialog centered
 * and the offset only shifts it from there.
 * Closing the dialog removes the offset: the next open starts centered.
 */
export declare const dragDialog: import("ember-modifier").FunctionBasedModifier<{
    Element: HTMLElement;
    Args: {
        Named: import("ember-modifier/-private/signature").EmptyObject;
        Positional: [];
    };
}>;
//# sourceMappingURL=drag-dialog.d.ts.map