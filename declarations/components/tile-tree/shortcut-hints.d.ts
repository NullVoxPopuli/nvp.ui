import "../variables.css";
import "./styles.css";
import type { TOC } from "@ember/component/template-only";
export interface WindowShortcutHintsSignature {
    /**
     * The `<dl>` element. Give it a name with `aria-label` or `aria-labelledby`.
     */
    Element: HTMLDListElement;
}
/**
 * The keys of `windowShortcuts`, with the letters of the layout of the user.
 * While it is on the page, it learns the letters from each key press.
 */
export declare const WindowShortcutHints: TOC<WindowShortcutHintsSignature>;
//# sourceMappingURL=shortcut-hints.d.ts.map