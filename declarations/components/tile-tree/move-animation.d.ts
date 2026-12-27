/**
 * What the animation needs from the container.
 */
export interface MoveHost {
    /**
     * The container, while it is on the page and not destroyed.
     */
    element(): HTMLElement | undefined;
    slots(): Iterable<HTMLElement>;
    /**
     * The slot of the window with the focus, such as the one that a drag moved.
     */
    active(): HTMLElement | undefined;
}
/**
 * Each window flies from where it was before a change to its new tile.
 */
export declare class MoveAnimation {
    #private;
    constructor(host: MoveHost);
    /**
     * In a render: measures the windows before the render moves them,
     * and animates each from there to its new tile after it.
     */
    queue(): void;
    /**
     * In an event, such as a click: `change` changes the page in the next render,
     * and the move waits for that render.
     */
    afterRender(change: () => void): void;
}
//# sourceMappingURL=move-animation.d.ts.map