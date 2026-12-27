import "./variables.css";
import "./focus.css";
import "ember-mobile-drawer/styles.css";
import "./drawer.css";
import Component from "@glimmer/component";
import type { ModifierLike, WithBoundArgs } from "@glint/template";
import type { Placement, SnapPoint } from "ember-mobile-drawer";
export type { Placement as DrawerPlacement, SnapPoint as DrawerSnapPoint };
declare class DrawerState {
    snapPoint: number;
    constructor(open: boolean);
}
export interface DrawerContentSignature {
    /**
     * The root of the drawer, which covers the viewport and has `role="dialog"`.
     */
    Element: HTMLDivElement;
    Args: {
        /**
         * The text of the heading in the title bar.
         *
         * The heading is the accessible name of the drawer.
         */
        title: string;
        /**
         * The edge of the screen that the drawer comes from. Default: `"bottom"`.
         */
        placement?: Placement;
        /**
         * How far the drawer can open: a number of pixels, a percentage of the screen,
         * or `"content"` for the size of its content.
         *
         * The drawer opens at the first one, and a drag moves it between them.
         * A drag can always close it, so `0` is not in the list. Default: `["content"]`.
         */
        snapPoints?: readonly SnapPoint[];
        /**
         * Accessible name of the close button. Default: `"Close"`.
         */
        closeLabel?: string;
        /**
         * @internal
         */
        isOpen: boolean;
        /**
         * @internal
         */
        snapPoint: number;
        /**
         * @internal
         */
        onSnapPointChange: (index: number) => void;
        /**
         * @internal
         */
        onClose: () => void;
        /**
         * @internal
         */
        close: () => void;
    };
    Blocks: {
        /**
         * The body of the drawer. It scrolls when it is too tall for the drawer.
         */
        default: [{
            close: () => void;
        }];
        /**
         * Actions at the bottom of the drawer, such as a `Button` that closes it.
         *
         * Without this block, the drawer has no footer.
         */
        footer: [{
            close: () => void;
        }];
    };
}
export interface Signature {
    Args: {
        /**
         * Opens or closes the drawer when the value changes.
         *
         * The drawer keeps its own state too,
         * so this value does not need to follow every open and close.
         */
        open?: boolean;
        /**
         * Called when the drawer starts to close, whatever closed it.
         */
        onClose?: () => void;
    };
    Blocks: {
        default: [
            {
                /**
                 * True while the drawer is open.
                 */
                isOpen: boolean;
                /**
                 * Opens the drawer at its first snap point.
                 */
                open: () => void;
                /**
                 * Closes the drawer.
                 */
                close: () => void;
                /**
                 * Put this modifier on the button that opens the drawer.
                 * Focus goes back to that button when the drawer closes.
                 */
                focusOnClose: ModifierLike<{
                    Element: HTMLElement;
                }>;
                /**
                 * The styled drawer, with a title bar, a body and a footer.
                 * Render it once.
                 */
                Drawer: WithBoundArgs<typeof DrawerContent, "isOpen" | "snapPoint" | "onSnapPointChange" | "onClose" | "close">;
            }
        ];
    };
}
declare class DrawerContent extends Component<DrawerContentSignature> {
    #private;
    /**
     * In the top layer, a `transform`, an `overflow` or a `z-index` around the drawer
     * does not change where it shows.
     *
     * The drawer joins the top layer again on each open,
     * so that it is in front of a dialog that opened before it.
     *
     * An element that is not on the page yet cannot join the top layer.
     * That happens when the content renders first, and is attached later.
     */
    topLayer: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: [boolean];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLElement;
    }>;
    get snapPoints(): SnapPoint[];
    get hasManySnapPoints(): boolean;
    /**
     * The spring of ember-mobile-drawer, with the `--duration-scale` of the page.
     * It reads the scale again on each open and close.
     */
    get spring(): {
        stiffness: number;
        damping: number;
        mass: number;
    };
}
/**
 * A modal panel that slides in from an edge of the screen,
 * with a title bar, a body and an optional footer.
 * A swipe moves it between its snap points, and closes it.
 *
 * It is a styled `MobileDrawer` from ember-mobile-drawer,
 * and its block gives the same values as the block of `Dialog`.
 */
export declare class Drawer extends Component<Signature> {
    #private;
    /**
     * A new value of `@open` replaces the state.
     */
    get state(): DrawerState;
    get isOpen(): boolean;
    open: () => void;
    close: () => void;
    moveTo: (snapPoint: number) => void;
    /**
     * ember-mobile-drawer returns the focus to the element that had it.
     * Safari does not focus a button on a click, so there that is not the trigger.
     */
    handleClose: () => void;
    focusOnClose: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: unknown[];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: HTMLElement;
    }>;
}
//# sourceMappingURL=drawer.d.ts.map