import type { Direction, WindowTile } from "./tree.ts";
/**
 * By the place of the key, as on a QWERTY keyboard,
 * so the keys keep their shape on each layout.
 */
export declare const DIRECTION_KEYS: readonly {
    code: string;
    direction: Direction;
}[];
export declare const letterOf: (code: string) => string;
/**
 * While it is on the page, learns the letters of the letter keys.
 * A key press is the truth. Some browsers report QWERTY in the layout map
 * for other layouts, so the map counts only until the first key press.
 * The letters stay in `localStorage` for the next visit.
 */
export declare const learnLayout: import("ember-modifier").FunctionBasedModifier<{
    Args: {
        Positional: unknown[];
        Named: import("ember-modifier/-private/signature").EmptyObject;
    };
    Element: Element;
}>;
/**
 * Keyboard shortcuts for a window in a `TileTree`,
 * with the focus in the window:
 *
 * - Alt (Option on a Mac) and a direction key moves the focus to the next window.
 * - Alt, Shift, and a direction key moves the window.
 * - Alt and R turns the split of the window.
 *
 * Alt, and not Super, because operating systems use Super to move their own windows.
 * The direction keys are in the places of I, J, K, and L on a QWERTY keyboard.
 * R goes by its letter. On a Mac, that is the letter that `WindowShortcutHints`
 * learned for the key, because Option changes the character that the key types.
 */
export declare const windowShortcuts: import("ember-modifier").FunctionBasedModifier<{
    Element: HTMLElement;
    Args: {
        Named: import("ember-modifier/-private/signature").EmptyObject;
        Positional: [tile: WindowTile];
    };
}>;
//# sourceMappingURL=shortcuts.d.ts.map