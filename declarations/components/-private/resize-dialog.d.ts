/**
 * An edge, or a corner as two edges, such as `"top left"`.
 */
export type ResizeEdge = "top" | "right" | "bottom" | "left" | "top left" | "top right" | "bottom right" | "bottom left";
/**
 * A pointer drag on the element moves one edge or corner
 * of the `<dialog>` that holds the element.
 * The opposite edges stay where they are, and the dialog stays in the viewport.
 *
 * The size is an inline `width` and `height`.
 * The browser keeps the dialog centered, so each move also corrects the `translate`.
 * Closing the dialog removes the size: the next open starts at the default size.
 */
export declare const resizeDialog: import("ember-modifier").FunctionBasedModifier<{
    Element: HTMLElement;
    Args: {
        Named: import("ember-modifier/-private/signature").EmptyObject;
        Positional: [edge: ResizeEdge];
    };
}>;
//# sourceMappingURL=resize-dialog.d.ts.map